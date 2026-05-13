import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pfe_app/services/api_service.dart';
import 'package:provider/provider.dart';
import 'package:pfe_app/provider/auth_provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pfe_app/screens/userScreens/create_outing_page.dart';
import 'package:pfe_app/screens/userScreens/sites.dart';
import 'package:pfe_app/screens/userScreens/sorties.dart';

class _IAMessage {
  String text;
  final bool isUser;
  final String time;
  List<String> reactions;

  _IAMessage({
    required this.text,
    required this.isUser,
    required this.time,
    this.reactions = const [],
  });
}

class AiChatPage extends StatefulWidget {
  const AiChatPage({super.key});

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage> {
  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final List<_IAMessage> _messages = [];
  final List<Map<String, dynamic>> _history = []; // History in standard role/content format
  
  bool _isTyping = false;
  bool _isListening = false;
  late stt.SpeechToText _speech;
  late FlutterTts _flutterTts;
  String _userId = '';
  Map<String, dynamic>? _currentUser;
  int? _editingIndex;
  
  String _selectedLocale = 'fr-FR';
  final List<Map<String, String>> _availableLocales = [
    {'name': 'Français', 'code': 'fr-FR', 'flag': '🇫🇷'},
    {'name': 'English', 'code': 'en-US', 'flag': '🇺🇸'},
    {'name': 'العربية', 'code': 'ar-TN', 'flag': '🇹🇳'},
  ];

  final Map<String, Map<String, String>> _uiStrings = {
    'fr-FR': {
      'hint': 'Posez une question...',
      'listening': 'Écoute...',
      'error_mic': 'Permission micro refusée',
    },
    'en-US': {
      'hint': 'Ask a question...',
      'listening': 'Listening...',
      'error_mic': 'Microphone permission denied',
    },
    'ar-TN': {
      'hint': 'اطرح سؤالاً...',
      'listening': 'جاري الاستماع...',
      'error_mic': 'تم رفض إذن الميكروفون',
    },
  };

  @override
  void initState() {
    super.initState();
    _initAI();
    _initSpeech();
    _initTts();
    _loadUser();
    
    // Add initial greeting
    _addMessage(
      'Bonjour ! Je suis votre assistant IA Campy Outdoor. 🏕️\n\nJe peux vous aider à :\n• Trouver des sites de camping près de chez vous\n• Planifier et créer vos sorties outdoor automatiquement\n• Suggérer le matériel nécessaire\n• Répondre à toutes vos questions camping !\n\nQue souhaitez-vous faire ?',
      false,
      addToHistory: false,
    );
  }

  void _loadUser() async {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    setState(() {
      _currentUser = {
        'id': user?.id,
        'nom': user?.name,
        'email': user?.email,
      };
      _userId = user?.id.toString() ?? '1';
    });
  }

  void _initAI() {
    // History can be pre-filled with a system instruction if needed on backend
  }

  void _initSpeech() async {
    _speech = stt.SpeechToText();
  }

  void _initTts() {
    _flutterTts = FlutterTts();
    _updateTtsLanguage();
    _flutterTts.setPitch(1.0);
    _flutterTts.setSpeechRate(0.5);
  }

  void _updateTtsLanguage() async {
    await _flutterTts.setLanguage(_selectedLocale);
  }

  void _setLanguage(String locale) {
    setState(() {
      _selectedLocale = locale;
    });
    _updateTtsLanguage();
  }

  void _speak(String text) async {
    await _flutterTts.speak(text);
  }

  void _stopSpeaking() async {
    await _flutterTts.stop();
  }

  void _listen() async {
    if (!_isListening) {
      PermissionStatus status = await Permission.microphone.request();
      if (status.isGranted) {
        bool available = await _speech.initialize(
          onStatus: (val) {
            if (val == 'done' || val == 'notListening') {
              setState(() => _isListening = false);
            }
          },
          onError: (val) => print('STT Error: $val'),
        );
        if (available) {
          setState(() => _isListening = true);
          _speech.listen(
            localeId: _selectedLocale,
            onResult: (val) => setState(() {
              _ctrl.text = val.recognizedWords;
            }),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_uiStrings[_selectedLocale]!['error_mic']!)),
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  void _addMessage(String text, bool isUser, {bool addToHistory = true}) {
    final now = TimeOfDay.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    setState(() {
      _messages.add(_IAMessage(text: text, isUser: isUser, time: timeStr, reactions: []));
      if (addToHistory) {
        _history.add({
          "role": isUser ? "user" : "assistant",
          "content": text
        });
      }
    });
    _scrollDown();
  }

  Future<void> _send([String? override]) async {
    final text = override ?? _ctrl.text.trim();
    if (text.isEmpty) return;

    if (_editingIndex != null) {
      setState(() {
        _messages[_editingIndex!].text = text;
        if (_editingIndex! < _history.length) {
          _history[_editingIndex!]['content'] = text;
        }
        _editingIndex = null;
      });
      _ctrl.clear();
      return;
    }

    _addMessage(text, true);
    _ctrl.clear();
    
    setState(() => _isTyping = true);
    _scrollDown();

    try {
      final response = await ApiService.post('/chatbot', {
        'message': text,
        'history': _history.sublist(0, _history.length - 1),
        'userId': _userId,
        'language': _selectedLocale,
      });

      final data = jsonDecode(response.body);
      
      if (mounted) {
        setState(() => _isTyping = false);
        if (data['response'] != null) {
          _addMessage(data['response'], false);
          
          // Handle tool-based navigation or actions
          if (data['toolUsed'] == 'navigate_to') {
            _handleNavigation(data['toolArgs']['page']);
          }
        } else {
          _addMessage("Désolé, je rencontre des difficultés techniques.", false);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isTyping = false);
        _addMessage("Erreur de connexion au serveur IA.", false);
      }
    }
    _scrollDown();
  }

  void _handleNavigation(String page) {
    Widget? target;
    switch (page) {
      case 'sites': target = const Sites(); break;
      case 'sorties': target = const Sorties(); break;
      case 'create_sortie': target = const CreateOutingPage(); break;
      default: return;
    }
    
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        Navigator.push(context, MaterialPageRoute(builder: (_) => target!));
      }
    });
  }

  void _scrollDown() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showMessageActions(_IAMessage msg, int index) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: ['👍', '❤️', '😂', '😮', '😢', '🔥'].map((emoji) => InkWell(
                  onTap: () {
                    setState(() {
                      if (!msg.reactions.contains(emoji)) {
                        msg.reactions = List.from(msg.reactions)..add(emoji);
                      }
                    });
                    Navigator.pop(context);
                  },
                  child: Text(emoji, style: const TextStyle(fontSize: 24)),
                )).toList(),
              ),
            ),
            const Divider(),
            if (msg.isUser)
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.blue),
                title: const Text('Modifier'),
                onTap: () {
                  Navigator.pop(context);
                  _ctrl.text = msg.text;
                  setState(() => _editingIndex = index);
                },
              ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Supprimer'),
              onTap: () {
                setState(() {
                  _messages.removeAt(index);
                  if (index < _history.length) {
                    _history.removeAt(index);
                  }
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Message supprimé')));
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showUserInfo() {
    if (_currentUser == null) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Informations Utilisateur'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.green[100],
              child: Text(
                (_currentUser!['nom'] ?? 'U')[0].toUpperCase(),
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.green[700]),
              ),
            ),
            const SizedBox(height: 16),
            Text('Nom: ${_currentUser!['nom'] ?? 'N/A'}', style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('Email: ${_currentUser!['email'] ?? 'N/A'}'),
            Text('ID: $_userId'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer')),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[700],
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.green[200]!,
              Colors.green[400]!,
              Colors.green[600]!,
              Colors.green[800]!,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const CircleAvatar(
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.smart_toy, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Assistant Smart IA',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Campy Outdoor • En ligne',
                            style: TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: Text(
                        _availableLocales.firstWhere((l) => l['code'] == _selectedLocale)['flag']!,
                        style: const TextStyle(fontSize: 20),
                      ),
                      onSelected: _setLanguage,
                      itemBuilder: (context) => _availableLocales.map((locale) {
                        return PopupMenuItem<String>(
                          value: locale['code'],
                          child: Row(
                            children: [
                              Text(locale['flag']!, style: const TextStyle(fontSize: 18)),
                              const SizedBox(width: 10),
                              Text(locale['name']!),
                            ],
                          ),
                        );
                      }).toList().cast<PopupMenuEntry<String>>(),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.volume_off, color: Colors.white70),
                      onPressed: _stopSpeaking,
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, color: Colors.white),
                      onSelected: (v) {
                        if (v == 'info') _showUserInfo();
                        if (v == 'clear') setState(() { _messages.clear(); _history.clear(); });
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'info', child: Row(children: [Icon(Icons.person_outline), SizedBox(width: 8), Text('Infos utilisateur')])),
                        const PopupMenuItem(value: 'clear', child: Row(children: [Icon(Icons.delete_outline), SizedBox(width: 8), Text('Vider la discussion')])),
                      ],
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                  ],
                ),
              ),

              // Messages list
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8FAF8),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: ListView.builder(
                            controller: _scroll,
                            padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                            itemCount: _messages.length + (_isTyping ? 1 : 0),
                            itemBuilder: (context, i) {
                              if (_isTyping && i == _messages.length) {
                                return _TypingIndicator();
                              }
                              return GestureDetector(
                                onLongPress: () => _showMessageActions(_messages[i], i),
                                child: _IaBubble(
                                  msg: _messages[i],
                                  onSpeak: () => _speak(_messages[i].text),
                                ),
                              );
                            },
                          ),
                        ),

                        // Input
                        Container(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, -2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: _listen,
                                child: CircleAvatar(
                                  backgroundColor: _isListening ? Colors.red : Colors.green[50],
                                  child: Icon(
                                    _isListening ? Icons.mic : Icons.mic_none,
                                    color: _isListening ? Colors.white : Colors.green[700],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: _ctrl,
                                  decoration: InputDecoration(
                                    hintText: _isListening 
                                        ? _uiStrings[_selectedLocale]!['listening'] 
                                        : _uiStrings[_selectedLocale]!['hint'],
                                    border: InputBorder.none,
                                    hintStyle: TextStyle(color: Colors.grey[400]),
                                  ),
                                  onSubmitted: (_) => _send(),
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.send_rounded, color: Colors.green[700]),
                                onPressed: _send,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IaBubble extends StatelessWidget {
  final _IAMessage msg;
  final VoidCallback onSpeak;
  const _IaBubble({required this.msg, required this.onSpeak});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: msg.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: msg.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!msg.isUser) ...[
                const CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.green,
                  child: Icon(Icons.smart_toy, color: Colors.white, size: 14),
                ),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: msg.isUser ? Colors.green[600] : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(20),
                      topRight: const Radius.circular(20),
                      bottomLeft: Radius.circular(msg.isUser ? 20 : 4),
                      bottomRight: Radius.circular(msg.isUser ? 4 : 20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        msg.text,
                        style: TextStyle(
                          color: msg.isUser ? Colors.white : Colors.black87,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!msg.isUser)
                            IconButton(
                              icon: const Icon(Icons.volume_up, size: 14, color: Colors.grey),
                              onPressed: onSpeak,
                              constraints: const BoxConstraints(),
                              padding: EdgeInsets.zero,
                            ),
                          const Spacer(),
                            Text(
                              msg.time,
                              style: TextStyle(
                                color: msg.isUser ? Colors.white70 : Colors.grey[500],
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                        if (msg.reactions.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 4,
                            children: msg.reactions.map((emoji) => Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              decoration: BoxDecoration(
                                color: msg.isUser ? Colors.white24 : Colors.grey[100],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(emoji, style: const TextStyle(fontSize: 10)),
                            )).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (msg.isUser) ...[
                  const SizedBox(width: 8),
                  const CircleAvatar(
                    radius: 14,
                    backgroundColor: Colors.blueGrey,
                    child: Icon(Icons.person, color: Colors.white, size: 14),
                  ),
                ],
            ],
          ),
        ],
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) => _Dot(delay: i * 200)),
        ),
      ),
    );
  }
}

class _Dot extends StatefulWidget {
  final int delay;
  const _Dot({required this.delay});
  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))..repeat(reverse: true);
    _anim = Tween<double>(begin: 0, end: -5).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Transform.translate(
          offset: Offset(0, _anim.value),
          child: Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle)),
        ),
      ),
    );
  }
}
