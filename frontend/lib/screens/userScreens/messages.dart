import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:pfe_app/services/api_service.dart';
import 'package:provider/provider.dart';
import 'package:pfe_app/provider/auth_provider.dart';
import 'package:pfe_app/widgets/input/custom_input.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';
import 'package:pfe_app/config/api_config.dart';
import 'package:pfe_app/screens/userScreens/select_user_page.dart';

//  Data model
// ─────────────────────────────────────────────
class Conversation {
  final String id;
  final bool isGroup;
  final String name;
  final String lastMessage;
  final String time;
  final int unread;
  final String initials;
  final Color avatarColor;
  final List<ChatMessage> messages;

  final bool isSortie;
  final bool isSite;

  Conversation({
    required this.id,
    required this.isGroup,
    this.isSortie = false,
    this.isSite = false,
    required this.name,
    required this.lastMessage,
    required this.time,
    required this.unread,
    required this.initials,
    required this.avatarColor,
    required this.messages,
  });
}

// ─────────────────────────────────────────────
//  Main screen
// ─────────────────────────────────────────────
class Messages extends StatefulWidget {
  const Messages({super.key});

  @override
  State<Messages> createState() => _MessagesState();
}

class _MessagesState extends State<Messages> {
  String _search = '';
  List<Conversation> _conversations = [];
  bool _isLoading = true;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    final userId = user?.id;

    if (mounted) {
      setState(() {
        _currentUserId = userId?.toString();
      });
    }

    if (userId == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final response = await ApiService.get('/messages/$userId');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        Map<String, Conversation> convoMap = {};

        for (var msg in data) {
          final isSortie = msg['sortie_id'] != null;
          final isSite = msg['site_id'] != null;
          final isGroup = isSortie || isSite;

          final partnerId = isSortie
              ? msg['sortie_id'].toString()
              : (isSite 
                  ? msg['site_id'].toString()
                  : (msg['expediteur_id'].toString() == userId.toString()
                        ? msg['destinataire_id']?.toString()
                        : msg['expediteur_id']?.toString()));

          if (partnerId == null && !isGroup) continue;

          final reactionsData = msg['reactions'];
          List<String> reactions = [];
          if (reactionsData != null) {
            try {
              reactions = List<String>.from(reactionsData is String ? jsonDecode(reactionsData) : reactionsData);
            } catch (_) {}
          }

          final convoId = isSortie 
              ? 'sortie_$partnerId' 
              : (isSite ? 'site_$partnerId' : 'user_$partnerId');

          if (!convoMap.containsKey(convoId)) {
            final name = isSortie
                ? (msg['sortie_titre'] ?? 'Groupe Sortie')
                : (isSite 
                    ? (msg['site_nom'] ?? 'Groupe Camping')
                    : (msg['expediteur_id'].toString() == userId.toString()
                              ? msg['destinataire_nom']
                              : msg['expediteur_nom']) ??
                          'Utilisateur');

            convoMap[convoId] = Conversation(
              id: partnerId!,
              isGroup: isGroup,
              isSortie: isSortie,
              isSite: isSite,
              name: name,
              lastMessage: msg['contenu'] ?? '',
              time: _formatTime(msg['created_at']),
              unread: 0,
              initials: name.isNotEmpty
                  ? (name.length > 1
                        ? name.substring(0, 2).toUpperCase()
                        : name.toUpperCase())
                  : '??',
              avatarColor: isSortie 
                  ? Colors.brown 
                  : (isSite ? Colors.green[800]! : Colors.blue),
              messages: [],
            );
          }

          convoMap[convoId]!.messages.insert(
            0,
            ChatMessage(
              id: msg['id'].toString(),
              text: msg['contenu'] ?? '',
              mediaUrl: msg['media_url'],
              mediaType: msg['media_type'] ?? 'text',
              isMe: msg['expediteur_id'].toString() == userId.toString(),
              time: _formatTime(msg['created_at']),
              reactions: reactions,
            ),
          );
        }

        if (mounted) {
          setState(() {
            _conversations = convoMap.values.toList();
            _isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      print("Error loading messages: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatTime(String? isoDate) {
    if (isoDate == null) return '';
    try {
      final date = DateTime.parse(isoDate).toLocal();
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return '';
    }
  }

  List<Conversation> get _filtered => _conversations
      .where((c) => c.name.toLowerCase().contains(_search.toLowerCase()))
      .toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: Theme.of(context).brightness == Brightness.light
                ? [
                    const Color.fromARGB(255, 168, 215, 172),
                    const Color.fromARGB(255, 255, 255, 255),
                  ]
                : [const Color(0xFF1B5E20), const Color(0xFF121212)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Messages',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [Shadow(blurRadius: 4, color: Colors.black26)],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SelectUserPage()),
                      ).then((_) => _loadMessages()),
                      child: const CircleAvatar(
                        backgroundColor: Colors.white24,
                        child: Icon(Icons.edit, color: Colors.white, size: 20),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Search bar ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: AppSearchField(
                  hintText: 'Rechercher une conversation...',
                  onChanged: (v) => setState(() => _search = v),
                ),
              ),
              const SizedBox(height: 14),

              // ── List ──
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _filtered.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.chat_bubble_outline,
                              size: 60,
                              color: Colors.white54,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Aucune conversation trouvée',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 100),
                        itemCount: _filtered.length,
                        itemBuilder: (context, i) => _ConvoTile(
                          convo: _filtered[i],
                          onTap: () =>
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChatPage(
                                    convo: _filtered[i],
                                    currentUserId: _currentUserId ?? '',
                                  ),
                                ),
                              ).then(
                                (_) => _loadMessages(),
                              ), // Reload messages when coming back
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

// ─────────────────────────────────────────────
//  Conversation tile
// ─────────────────────────────────────────────
class _ConvoTile extends StatelessWidget {
  final Conversation convo;
  final VoidCallback onTap;
  const _ConvoTile({required this.convo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 26,
                  backgroundColor: convo.avatarColor.withOpacity(0.15),
                  child: Text(
                    convo.initials,
                    style: TextStyle(
                      color: convo.avatarColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Name + message
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        convo.name,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: convo.unread > 0
                              ? FontWeight.bold
                              : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        convo.lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: convo.unread > 0
                              ? Colors.black87
                              : Colors.grey,
                          fontWeight: convo.unread > 0
                              ? FontWeight.w500
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Time + badge
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      convo.time,
                      style: TextStyle(
                        fontSize: 11,
                        color: convo.unread > 0
                            ? Colors.green[700]
                            : Colors.grey,
                        fontWeight: convo.unread > 0
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (convo.unread > 0)
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.green[700],
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${convo.unread}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    else
                      const SizedBox(height: 18),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Chat page
// ─────────────────────────────────────────────
class ChatMessage {
  final String? id;
  final String text;
  final String? mediaUrl;
  final String mediaType;
  final bool isMe;
  final String time;
  List<String> reactions;
  ChatMessage({
    this.id,
    required this.text,
    this.mediaUrl,
    this.mediaType = 'text',
    required this.isMe,
    required this.time,
    this.reactions = const [],
  });
}

class ChatPage extends StatefulWidget {
  final Conversation convo;
  final String currentUserId;
  const ChatPage({required this.convo, required this.currentUserId});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  late List<ChatMessage> _messages;
  bool _isLoading = false;
  
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isRecording = false;
  final ImagePicker _picker = ImagePicker();
  String? _recordingPath;
  String? _editingMessageId;

  @override
  void initState() {
    super.initState();
    _messages = List.from(widget.convo.messages);
    if (_messages.isEmpty) {
      _fetchMessages();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  Future<void> _fetchMessages() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.get('/messages/${widget.currentUserId}');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        List<ChatMessage> convoMessages = [];
        
        for (var msg in data) {
          final isSortie = msg['sortie_id']?.toString() == widget.convo.id && widget.convo.isSortie;
          final isSite = msg['site_id']?.toString() == widget.convo.id && widget.convo.isSite;
          final isUser = !widget.convo.isGroup && (
            (msg['expediteur_id']?.toString() == widget.currentUserId && msg['destinataire_id']?.toString() == widget.convo.id) ||
            (msg['expediteur_id']?.toString() == widget.convo.id && msg['destinataire_id']?.toString() == widget.currentUserId)
          );

          if (isSortie || isSite || isUser) {
            final reactionsData = msg['reactions'];
            List<String> reactions = [];
            if (reactionsData != null) {
              try {
                reactions = List<String>.from(reactionsData is String ? jsonDecode(reactionsData) : reactionsData);
              } catch (_) {}
            }

            convoMessages.insert(0, ChatMessage(
              id: msg['id'].toString(),
              text: msg['contenu'] ?? '',
              mediaUrl: msg['media_url'],
              mediaType: msg['media_type'] ?? 'text',
              isMe: msg['expediteur_id'].toString() == widget.currentUserId.toString(),
              time: _formatTime(msg['created_at']),
              reactions: reactions,
            ));
          }
        }
        
        if (mounted) {
          setState(() {
            _messages = convoMessages;
            _isLoading = false;
          });
          Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
        }
      }
    } catch (e) {
      print("Error fetching chat messages: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _handleHeaderAction(String action) async {
    if (action == 'clear') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Vider la discussion ?'),
          content: const Text('Tous les messages seront supprimés pour vous.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Vider', style: TextStyle(color: Colors.red))),
          ],
        ),
      );

      if (confirm == true) {
        setState(() => _messages.clear());
        try {
          String url = '/messages/conversation/${widget.currentUserId}/${widget.convo.id}';
          if (widget.convo.isSortie) url += '?sortieId=${widget.convo.id}';
          if (widget.convo.isSite) url += '?siteId=${widget.convo.id}';
          await ApiService.delete(url);
        } catch (e) {
          print('Error clearing messages: $e');
        }
      }
    } else if (action == 'info') {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(widget.convo.name),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: widget.convo.avatarColor.withOpacity(0.2),
                child: Text(
                  widget.convo.initials,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: widget.convo.avatarColor),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Type'),
                subtitle: Text(widget.convo.isSortie ? "Groupe Sortie" : (widget.convo.isSite ? "Groupe Camping" : "Contact")),
              ),
              ListTile(
                leading: const Icon(Icons.tag),
                title: const Text('ID'),
                subtitle: Text(widget.convo.id),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer')),
          ],
        ),
      );
    }
  }

  void _showMessageActions(ChatMessage msg, int index) {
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
                  onTap: () async {
                    setState(() {
                      if (!msg.reactions.contains(emoji)) {
                        msg.reactions.add(emoji);
                      }
                    });
                    Navigator.pop(context);
                    if (msg.id != null) {
                      await ApiService.patch('/messages/${msg.id}/reactions', {'reactions': msg.reactions});
                    }
                  },
                  child: Text(emoji, style: const TextStyle(fontSize: 24)),
                )).toList(),
              ),
            ),
            const Divider(),
            if (msg.isMe)
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.blue),
                title: const Text('Modifier'),
                onTap: () {
                  Navigator.pop(context);
                  _controller.text = msg.text;
                  setState(() => _editingMessageId = msg.id);
                },
              ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Supprimer'),
              onTap: () async {
                setState(() => _messages.removeAt(index));
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Message supprimé')));
                if (msg.id != null) {
                  await ApiService.delete('/messages/${msg.id}');
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(String? isoDate) {
    if (isoDate == null) return '';
    try {
      final date = DateTime.parse(isoDate).toLocal();
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return '';
    }
  }

  @override
  void dispose() {
    _audioRecorder.dispose();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scroll.hasClients) {
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _send({String? text, String? mediaUrl, String mediaType = 'text'}) async {
    final content = text ?? _controller.text.trim();
    if (content.isEmpty && mediaUrl == null) return;

    if (_editingMessageId != null) {
      final msgIndex = _messages.indexWhere((m) => m.id == _editingMessageId);
      if (msgIndex != -1) {
        setState(() {
          _messages[msgIndex] = ChatMessage(
            id: _editingMessageId,
            text: content,
            mediaUrl: _messages[msgIndex].mediaUrl,
            mediaType: _messages[msgIndex].mediaType,
            isMe: true,
            time: _messages[msgIndex].time,
            reactions: _messages[msgIndex].reactions,
          );
        });
        
        try {
          await ApiService.patch('/messages/$_editingMessageId', {'contenu': content});
        } catch (e) {
          print('Error updating message: $e');
        }
      }
      setState(() => _editingMessageId = null);
      _controller.clear();
      return;
    }

    final currentUserId = widget.currentUserId;
    if (currentUserId.isEmpty) return;

    final newMessageIndex = _messages.length;
    final newMessage = ChatMessage(
      text: content,
      mediaUrl: mediaUrl,
      mediaType: mediaType,
      isMe: true,
      time:
          '${TimeOfDay.now().hour.toString().padLeft(2, '0')}:${TimeOfDay.now().minute.toString().padLeft(2, '0')}',
    );

    setState(() {
      _messages.add(newMessage);
    });
    if (text == null) _controller.clear();

    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);

    try {
      final body = {
        'expediteur_id': int.parse(currentUserId),
        'destinataire_id': widget.convo.isGroup ? null : int.parse(widget.convo.id),
        'sortie_id': widget.convo.isSortie ? int.parse(widget.convo.id) : null,
        'site_id': widget.convo.isSite ? int.parse(widget.convo.id) : null,
        'contenu': content,
        'media_url': mediaUrl,
        'media_type': mediaType,
      };
      final response = await ApiService.post('/messages', body);
      if (response.statusCode == 201) {
        final resData = jsonDecode(response.body);
        setState(() {
          _messages[newMessageIndex] = ChatMessage(
            id: resData['id'].toString(),
            text: content,
            mediaUrl: mediaUrl,
            mediaType: mediaType,
            isMe: true,
            time: newMessage.time,
          );
        });
      }
    } catch (e) {
      print('Error sending message: $e');
    }
  }

  Future<void> _pickMedia(bool isVideo) async {
    final XFile? file = isVideo 
        ? await _picker.pickVideo(source: ImageSource.gallery)
        : await _picker.pickImage(source: ImageSource.gallery);
    
    if (file != null) {
      final url = await _uploadFile(File(file.path));
      if (url != null) {
        _send(mediaUrl: url, mediaType: isVideo ? 'video' : 'image');
      }
    }
  }

  Future<String?> _uploadFile(File file) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.baseUrl}/upload'),
      );
      request.files.add(await http.MultipartFile.fromPath('file', file.path));
      
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['url'];
      }
      return null;
    } catch (e) {
      print('Upload error: $e');
      return null;
    }
  }

  Future<void> _toggleRecording() async {
    try {
      if (_isRecording) {
        final path = await _audioRecorder.stop();
        setState(() => _isRecording = false);
        if (path != null) {
          final file = File(path);
          if (await file.exists() && await file.length() > 0) {
            final url = await _uploadFile(file);
            if (url != null) {
              _send(mediaUrl: url, mediaType: 'audio');
            }
          } else {
            print('Recording file is empty or missing');
          }
        }
      } else {
        if (await _audioRecorder.hasPermission()) {
          final directory = await getTemporaryDirectory();
          final path = '${directory.path}/audio_${DateTime.now().millisecondsSinceEpoch}.m4a';
          
          await _audioRecorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path);
          setState(() {
            _isRecording = true;
            _recordingPath = path;
          });
        }
      }
    } catch (e) {
      print('Recording error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: Theme.of(context).brightness == Brightness.light
                ? [const Color(0xFFE8F5E9), Colors.white]
                : [const Color(0xFF1B5E20), const Color(0xFF121212)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    CircleAvatar(
                      backgroundColor: widget.convo.avatarColor.withOpacity(
                        0.2,
                      ),
                      child: Text(
                        widget.convo.initials,
                        style: TextStyle(
                          color: widget.convo.avatarColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.convo.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Text(
                            'En ligne',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, color: Colors.white),
                      onSelected: (v) => _handleHeaderAction(v),
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'info', child: Text('Infos')),
                        const PopupMenuItem(value: 'clear', child: Text('Vider la discussion')),
                        const PopupMenuItem(value: 'block', child: Text('Bloquer', style: TextStyle(color: Colors.red))),
                      ],
                    ),
                  ],
                ),
              ),

              // Messages
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.light
                        ? const Color(0xFFF5F5F5)
                        : const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                    child: ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                      itemCount: _messages.length,
                      itemBuilder: (context, i) => GestureDetector(
                        onLongPress: () => _showMessageActions(_messages[i], i),
                        child: _Bubble(msg: _messages[i]),
                      ),
                    ),
                  ),
                ),
              ),
              if (_isLoading)
                const LinearProgressIndicator(
                  backgroundColor: Colors.transparent,
                  color: Colors.green,
                ),

              // Input bar
              Container(
                color: Theme.of(context).brightness == Brightness.light
                    ? const Color(0xFFF5F5F5)
                    : const Color(0xFF1E1E1E),
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.add_photo_alternate_outlined,
                        color: Colors.green[700],
                      ),
                      onPressed: () => _pickMedia(false),
                    ),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _controller,
                          onChanged: (v) => setState(() {}),
                          decoration: const InputDecoration(
                            hintText: 'Écrire un message...',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          onSubmitted: (_) => _send(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _isRecording
                        ? GestureDetector(
                            onTap: _toggleRecording,
                            child: CircleAvatar(
                              backgroundColor: Colors.red,
                              radius: 24,
                              child: const Icon(
                                Icons.stop,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          )
                        : _controller.text.isEmpty
                            ? GestureDetector(
                                onTap: _toggleRecording,
                                child: CircleAvatar(
                                  backgroundColor: Colors.green[700],
                                  radius: 24,
                                  child: const Icon(
                                    Icons.mic,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              )
                            : GestureDetector(
                                onTap: _send,
                                child: CircleAvatar(
                                  backgroundColor: Colors.green[700],
                                  radius: 24,
                                  child: const Icon(
                                    Icons.send,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final ChatMessage msg;
  const _Bubble({required this.msg});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: msg.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.72,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: msg.isMe ? Colors.green[700] : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(msg.isMe ? 16 : 4),
            bottomRight: Radius.circular(msg.isMe ? 4 : 16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (msg.mediaType == 'image' && msg.mediaUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  msg.mediaUrl!.startsWith('http') 
                      ? msg.mediaUrl! 
                      : '${ApiConfig.mediaBaseUrl}${msg.mediaUrl}',
                  fit: BoxFit.cover,
                ),
              ),
            if (msg.mediaType == 'audio' && msg.mediaUrl != null)
              _AudioPlayerWidget(
                url: msg.mediaUrl!.startsWith('http') 
                    ? msg.mediaUrl! 
                    : '${ApiConfig.mediaBaseUrl}${msg.mediaUrl}',
                isMe: msg.isMe,
              ),
            if (msg.text.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: msg.mediaUrl != null ? 8 : 0),
                child: Text(
                  msg.text,
                  style: TextStyle(
                    color: msg.isMe ? Colors.white : Colors.black87,
                    fontSize: 14,
                  ),
                ),
              ),
            const SizedBox(height: 3),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  msg.time,
                  style: TextStyle(
                    color: msg.isMe ? Colors.white70 : Colors.grey,
                    fontSize: 10,
                  ),
                ),
                if (msg.reactions.isNotEmpty) ...[
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      msg.reactions.join(''),
                      style: const TextStyle(fontSize: 10),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AudioPlayerWidget extends StatefulWidget {
  final String url;
  final bool isMe;
  const _AudioPlayerWidget({required this.url, required this.isMe});

  @override
  State<_AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<_AudioPlayerWidget> {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
    _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _isPlaying = false);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  void _togglePlay() async {
    if (_isPlaying) {
      try {
        await _player.pause();
        if (mounted) setState(() => _isPlaying = false);
      } catch (e) {
        print("Pause error: $e");
      }
      return;
    }

    try {
      Source source = widget.url.startsWith('http') 
          ? UrlSource(widget.url) 
          : DeviceFileSource(widget.url);

      print("Attempting to play: ${widget.url}");
      
      // Reset player state to avoid internal "Bad state" errors
      await _player.stop();
      await _player.setSource(source);
      
      // Small delay to allow the native side to initialize
      await Future.delayed(const Duration(milliseconds: 200));
      
      await _player.resume();
      if (mounted) setState(() => _isPlaying = true);
    } catch (e) {
      print("Audio player error for ${widget.url}: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur de lecture: $e'))
        );
        setState(() => _isPlaying = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: _togglePlay,
            child: Icon(
              _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
              color: widget.isMe ? Colors.white : Colors.green[700],
              size: 32,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                    trackHeight: 2,
                  ),
                  child: Slider(
                    value: _position.inSeconds.toDouble(),
                    max: _duration.inSeconds.toDouble() > 0 
                        ? _duration.inSeconds.toDouble() 
                        : 1.0,
                    activeColor: widget.isMe ? Colors.white : Colors.green[700],
                    inactiveColor: widget.isMe ? Colors.white30 : Colors.grey[300],
                    onChanged: (v) => _player.seek(Duration(seconds: v.toInt())),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    _duration == Duration.zero 
                        ? (_isPlaying ? 'Lecture en cours...' : 'Chargement...') 
                        : _formatDuration(_position),
                    style: TextStyle(
                      fontSize: 9,
                      color: widget.isMe ? Colors.white70 : Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String minutes = twoDigits(d.inMinutes.remainder(60));
    String seconds = twoDigits(d.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }
}
