import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:pfe_app/services/api_service.dart';
import 'package:pfe_app/services/auth_service.dart';

//  Data model
// ─────────────────────────────────────────────
class _Conversation {
  final String id;
  final bool isGroup;
  final String name;
  final String lastMessage;
  final String time;
  final int unread;
  final String initials;
  final Color avatarColor;
  final List<_ChatMessage> messages;

  _Conversation({
    required this.id,
    required this.isGroup,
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
  List<_Conversation> _conversations = [];
  bool _isLoading = true;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    final user = await AuthService.getCurrentUser();
    final userId = user['id'];

    if (mounted) {
      setState(() {
        _currentUserId = userId;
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
        Map<String, _Conversation> convoMap = {};

        for (var msg in data) {
          final isGroup = msg['sortie_id'] != null;
          final partnerId = isGroup
              ? msg['sortie_id'].toString()
              : (msg['expediteur_id'].toString() == userId
                    ? msg['destinataire_id']?.toString()
                    : msg['expediteur_id']?.toString());

          if (partnerId == null && !isGroup) continue;

          final convoId = isGroup ? 'group_$partnerId' : 'user_$partnerId';

          if (!convoMap.containsKey(convoId)) {
            final name = isGroup
                ? (msg['sortie_titre'] ?? 'Groupe')
                : (msg['expediteur_id'].toString() == userId
                          ? msg['destinataire_nom']
                          : msg['expediteur_nom']) ??
                      'Utilisateur';

            convoMap[convoId] = _Conversation(
              id: partnerId!,
              isGroup: isGroup,
              name: name,
              lastMessage: msg['contenu'] ?? '',
              time: _formatTime(msg['created_at']),
              unread: 0,
              initials: name.isNotEmpty
                  ? (name.length > 1
                        ? name.substring(0, 2).toUpperCase()
                        : name.toUpperCase())
                  : '??',
              avatarColor: isGroup ? Colors.brown : Colors.blue,
              messages: [],
            );
          }

          convoMap[convoId]!.messages.insert(
            0,
            _ChatMessage(
              text: msg['contenu'] ?? '',
              isMe: msg['expediteur_id'].toString() == userId,
              time: _formatTime(msg['created_at']),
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

  List<_Conversation> get _filtered => _conversations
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
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Messages',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [Shadow(blurRadius: 4, color: Colors.black26)],
                      ),
                    ),
                    CircleAvatar(
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.edit, color: Colors.white, size: 20),
                    ),
                  ],
                ),
              ),

              // ── Search ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    onChanged: (v) => setState(() => _search = v),
                    decoration: InputDecoration(
                      hintText: 'Rechercher une conversation...',
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      prefixIcon: Icon(Icons.search, color: Colors.green[700]),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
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
                                  builder: (_) => _ChatPage(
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
  final _Conversation convo;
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
class _ChatMessage {
  final String text;
  final bool isMe;
  final String time;
  _ChatMessage({required this.text, required this.isMe, required this.time});
}

class _ChatPage extends StatefulWidget {
  final _Conversation convo;
  final String currentUserId;
  const _ChatPage({required this.convo, required this.currentUserId});

  @override
  State<_ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<_ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  late List<_ChatMessage> _messages;

  @override
  void initState() {
    super.initState();
    _messages = List.from(widget.convo.messages);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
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

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final currentUserId = widget.currentUserId;
    if (currentUserId.isEmpty) return;

    final newMessage = _ChatMessage(
      text: text,
      isMe: true,
      time:
          '${TimeOfDay.now().hour.toString().padLeft(2, '0')}:${TimeOfDay.now().minute.toString().padLeft(2, '0')}',
    );

    setState(() {
      _messages.add(newMessage);
    });
    _controller.clear();

    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);

    try {
      final body = {
        'expediteur_id': int.parse(currentUserId),
        'destinataire_id': widget.convo.isGroup
            ? null
            : int.parse(widget.convo.id),
        'sortie_id': widget.convo.isGroup ? int.parse(widget.convo.id) : null,
        'contenu': text,
      };
      final response = await ApiService.post('/messages', body);
      if (response.statusCode != 201) {
        print('Failed to send message');
      }
    } catch (e) {
      print('Error sending message: $e');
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
                    IconButton(
                      icon: const Icon(Icons.more_vert, color: Colors.white),
                      onPressed: () {},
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
                      itemBuilder: (context, i) => _Bubble(msg: _messages[i]),
                    ),
                  ),
                ),
              ),

              // Input bar
              Container(
                color: Theme.of(context).brightness == Brightness.light
                    ? const Color(0xFFF5F5F5)
                    : const Color(0xFF1E1E1E),
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: Row(
                  children: [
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
                    GestureDetector(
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
  final _ChatMessage msg;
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
            Text(
              msg.text,
              style: TextStyle(
                color: msg.isMe ? Colors.white : Colors.black87,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              msg.time,
              style: TextStyle(
                color: msg.isMe ? Colors.white70 : Colors.grey,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
