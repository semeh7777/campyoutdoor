import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:pfe_app/config/api_config.dart';
import 'package:pfe_app/models/story_model.dart';
import 'package:pfe_app/provider/auth_provider.dart';
import 'package:pfe_app/services/story_service.dart';

// ─── Color helper ────────────────────────────────────────────────────────────
Color _hex(String hex) {
  try {
    return Color(int.parse(hex.replaceFirst('#', '0xFF')));
  } catch (_) {
    return const Color(0xFF2E7D32);
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  STORIES BANNER (horizontal row shown inside ExperiencesFeedScreen)
// ═══════════════════════════════════════════════════════════════════════════════

class StoriesBanner extends StatefulWidget {
  const StoriesBanner({super.key});
  @override
  State<StoriesBanner> createState() => _StoriesBannerState();
}

class _StoriesBannerState extends State<StoriesBanner> {
  List<StoryModel> _stories = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final s = await StoryService.fetchStories();
      if (mounted) setState(() { _stories = s; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<List<StoryModel>> get _grouped {
    final Map<int, List<StoryModel>> map = {};
    for (final s in _stories) {
      map.putIfAbsent(s.userId, () => []).add(s);
    }
    return map.values.toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final me = context.read<AuthProvider>().user;

    return Container(
      height: 180, 
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: _loading
          ? const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF2E7D32))))
          : ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _AddStoryBubble(onCreated: _load, isDark: isDark, userName: me?.name ?? 'Moi'),
                const SizedBox(width: 10),
                ..._grouped.map((group) => Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: _StoryBubble(
                    stories: group,
                    onViewed: _load,
                  ),
                )),
                if (_stories.isEmpty && !_loading)
                  Center(child: Text('Aucune story', style: TextStyle(color: isDark ? Colors.white54 : Colors.grey))),
              ],
            ),
    );
  }
}

class _AddStoryBubble extends StatelessWidget {
  final VoidCallback onCreated;
  final bool isDark;
  final String userName;
  const _AddStoryBubble({required this.onCreated, required this.isDark, required this.userName});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateStoryScreen()));
        onCreated();
      },
      child: Container(
        width: 110,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade200,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4, offset: const Offset(0, 2))],
        ),
        child: Column(children: [
          Expanded(
            flex: 2,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                gradient: LinearGradient(
                  colors: [const Color(0xFF1B5E20), Colors.green.shade400],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
              ),
              child: const Center(child: Icon(Icons.add_photo_alternate_rounded, color: Colors.white, size: 30)),
            ),
          ),
          Expanded(
            flex: 1,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Créer une', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  Text('story', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _StoryBubble extends StatelessWidget {
  final List<StoryModel> stories;
  final VoidCallback onViewed;
  const _StoryBubble({required this.stories, required this.onViewed});

  @override
  Widget build(BuildContext context) {
    final s = stories.first;
    final allViewed = stories.every((st) => st.iViewed);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () async {
        await Navigator.push(context, MaterialPageRoute(
          builder: (_) => StoryViewerScreen(stories: stories, initialIndex: 0),
        ));
        onViewed();
      },
      child: Container(
        width: 110,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          image: (s.mediaUrl != null && s.isImage)
              ? DecorationImage(image: NetworkImage(ApiConfig.normalizeUrl(s.mediaUrl!)), fit: BoxFit.cover)
              : null,
          color: (s.mediaUrl == null || !s.isImage) ? _hex(s.backgroundColor) : null,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                gradient: LinearGradient(
                  colors: [Colors.black.withValues(alpha: 0.3), Colors.transparent, Colors.black.withValues(alpha: 0.5)],
                  begin: Alignment.topCenter, end: Alignment.bottomCenter,
                ),
              ),
            ),
            if (s.isText && s.content != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    s.content!,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            Positioned(
              top: 8, left: 8,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: allViewed ? Colors.grey : const Color(0xFF1B5E20), width: 2),
                ),
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: const Color(0xFF2E7D32),
                  backgroundImage: s.authorAvatar != null ? NetworkImage(ApiConfig.normalizeUrl(s.authorAvatar!)) : null,
                  child: s.authorAvatar == null ? Text(s.authorName[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)) : null,
                ),
              ),
            ),
            Positioned(
              bottom: 8, left: 8, right: 8,
              child: Text(
                s.authorName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold, shadows: [Shadow(blurRadius: 2, color: Colors.black)]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


// ═══════════════════════════════════════════════════════════════════════════════
//  STORY VIEWER SCREEN (full-screen, swipe between stories)
// ═══════════════════════════════════════════════════════════════════════════════

class StoryViewerScreen extends StatefulWidget {
  final List<StoryModel> stories;
  final int initialIndex;
  const StoryViewerScreen({super.key, required this.stories, required this.initialIndex});
  @override
  State<StoryViewerScreen> createState() => _StoryViewerScreenState();
}

class _StoryViewerScreenState extends State<StoryViewerScreen> with TickerProviderStateMixin {
  late int _current;
  late List<StoryModel> _stories;
  late AnimationController _progressCtrl;
  final _replyCtrl = TextEditingController();
  bool _showReplyBar = false;
  bool _paused = false;

  static const _reactions = {'❤️': 'love', '😮': 'wow', '😂': 'haha', '👍': 'like', '🔥': 'fire', '👏': 'clap'};

  @override
  void initState() {
    super.initState();
    _current = widget.initialIndex;
    _stories = List.from(widget.stories);
    _progressCtrl = AnimationController(vsync: this);
    _startProgress();
    StoryService.markViewed(_stories[_current].id);
  }

  void _startProgress() {
    _progressCtrl.stop();
    _progressCtrl.reset();
    final dur = (_stories[_current].duration * 1000).clamp(3000, 15000);
    _progressCtrl.duration = Duration(milliseconds: dur);
    _progressCtrl.forward().whenComplete(() {
      if (!_paused && mounted) _nextStory();
    });
  }

  void _nextStory() {
    if (_current < _stories.length - 1) {
      setState(() => _current++);
      StoryService.markViewed(_stories[_current].id);
      _startProgress();
    } else {
      Navigator.pop(context);
    }
  }

  void _prevStory() {
    if (_current > 0) {
      setState(() => _current--);
      _startProgress();
    }
  }

  void _pause() { setState(() => _paused = true); _progressCtrl.stop(); }
  void _resume() { if (_paused) { setState(() => _paused = false); _progressCtrl.forward().whenComplete(() { if (mounted) _nextStory(); }); } }

  Future<void> _react(String emoji) async {
    final type = _reactions[emoji]!;
    _pause();
    try {
      final result = await StoryService.reactToStory(_stories[_current].id, type);
      final s = _stories[_current];
      StoryModel updated;
      if (result['action'] == 'removed') {
        updated = s.copyWith(clearMyReaction: true, reactionsCount: (s.reactionsCount - 1).clamp(0, 999999));
      } else {
        updated = s.copyWith(myReaction: type, reactionsCount: result['action'] == 'added' ? s.reactionsCount + 1 : s.reactionsCount);
      }
      setState(() => _stories[_current] = updated);
    } catch (_) {}
    _resume();
  }

  Future<void> _sendReply() async {
    final text = _replyCtrl.text.trim();
    if (text.isEmpty) return;
    await StoryService.replyToStory(_stories[_current].id, text);
    _replyCtrl.clear();
    setState(() => _showReplyBar = false);
    _resume();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Réponse envoyée ✓'), backgroundColor: Color(0xFF2E7D32)));
  }

  @override
  void dispose() { _progressCtrl.dispose(); _replyCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final s = _stories[_current];
    final me = context.read<AuthProvider>().user;
    final isMyStory = me?.id == s.userId;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onLongPressStart: (_) => _pause(),
        onLongPressEnd: (_) => _resume(),
        onTapUp: (d) {
          final w = MediaQuery.of(context).size.width;
          if (d.globalPosition.dx < w / 3) _prevStory(); else _nextStory();
        },
        child: Stack(children: [
          // Background
          Positioned.fill(child: _buildBackground(s)),

          // Progress bars
          Positioned(top: MediaQuery.of(context).padding.top + 8, left: 8, right: 8,
            child: Row(children: List.generate(_stories.length, (i) => Expanded(
              child: Container(
                height: 3, margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(color: Colors.white30, borderRadius: BorderRadius.circular(2)),
                child: i < _current
                    ? Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(2)))
                    : i == _current
                        ? AnimatedBuilder(
                            animation: _progressCtrl,
                            builder: (_, __) => FractionallySizedBox(
                              widthFactor: _progressCtrl.value, alignment: Alignment.centerLeft,
                              child: Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(2))),
                            ))
                        : const SizedBox(),
              ),
            ))),
          ),

          // Header
          Positioned(top: MediaQuery.of(context).padding.top + 20, left: 12, right: 12,
            child: Row(children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFF2E7D32),
                backgroundImage: s.authorAvatar != null ? NetworkImage(ApiConfig.normalizeUrl(s.authorAvatar!)) : null,
                child: s.authorAvatar == null ? Text(s.authorName.isNotEmpty ? s.authorName[0].toUpperCase() : 'U', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)) : null,
              ),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.authorName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                Text(s.timeAgo, style: const TextStyle(color: Colors.white70, fontSize: 11)),
              ])),
              if (isMyStory)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
                  onSelected: (v) async {
                    if (v == 'delete') {
                      final ok = await StoryService.deleteStory(s.id);
                      if (ok && mounted) Navigator.pop(context);
                    }
                  },
                  itemBuilder: (_) => [const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline, color: Colors.red, size: 18), SizedBox(width: 8), Text('Supprimer', style: TextStyle(color: Colors.red))]))],
                )
              else
                IconButton(icon: const Icon(Icons.close_rounded, color: Colors.white), onPressed: () => Navigator.pop(context)),
            ]),
          ),

          // Stats
          Positioned(bottom: 100, right: 16,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (s.reactionsCount > 0) ...[
                const Icon(Icons.favorite_rounded, color: Colors.pinkAccent, size: 22),
                Text('${s.reactionsCount}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                const SizedBox(height: 10),
              ],
              if (s.viewsCount > 0) ...[
                const Icon(Icons.visibility_rounded, color: Colors.white70, size: 22),
                Text('${s.viewsCount}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ]),
          ),

          // Reaction bar
          Positioned(bottom: 56, left: 12, right: 12,
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _reactions.entries.map((e) => GestureDetector(
                onTap: () => _react(e.key),
                child: AnimatedScale(
                  scale: s.myReaction == e.value ? 1.3 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: s.myReaction == e.value ? Colors.white24 : Colors.black38,
                      shape: BoxShape.circle,
                    ),
                    child: Text(e.key, style: const TextStyle(fontSize: 22)),
                  ),
                ),
              )).toList(),
            ),
          ),

          // Reply bar
          Positioned(bottom: 0, left: 0, right: 0,
            child: _showReplyBar
                ? Container(
                    padding: EdgeInsets.only(left: 12, right: 12, top: 8, bottom: MediaQuery.of(context).viewInsets.bottom + 8),
                    color: Colors.black87,
                    child: Row(children: [
                      Expanded(child: TextField(
                        controller: _replyCtrl,
                        autofocus: true,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Répondre à ${s.authorName}...',
                          hintStyle: const TextStyle(color: Colors.white54),
                          filled: true, fillColor: Colors.white12,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        ),
                        onSubmitted: (_) => _sendReply(),
                      )),
                      const SizedBox(width: 8),
                      GestureDetector(onTap: _sendReply,
                        child: Container(width: 40, height: 40, decoration: const BoxDecoration(color: Color(0xFF2E7D32), shape: BoxShape.circle),
                          child: const Icon(Icons.send_rounded, color: Colors.white, size: 18))),
                    ]),
                  )
                : GestureDetector(
                    onTap: () { _pause(); setState(() => _showReplyBar = true); },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12, left: 16, right: 80),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.white30)),
                      child: Text('Répondre à ${s.authorName}...', style: const TextStyle(color: Colors.white54, fontSize: 13)),
                    ),
                  ),
          ),
        ]),
      ),
    );
  }

  Widget _buildBackground(StoryModel s) {
    if (s.mediaUrl != null && s.isImage) {
      return Image.network(ApiConfig.normalizeUrl(s.mediaUrl!), fit: BoxFit.cover, width: double.infinity, height: double.infinity,
          errorBuilder: (_, __, ___) => _textBg(s));
    }
    return _textBg(s);
  }

  Widget _textBg(StoryModel s) => Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [_hex(s.backgroundColor), _hex(s.backgroundColor).withValues(alpha: 0.6), Colors.black87],
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
      ),
    ),
    child: s.content != null
        ? Center(child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 100),
            child: Text(s.content!, textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, height: 1.5, shadows: [Shadow(color: Colors.black54, blurRadius: 8)])),
          ))
        : null,
  );
}

// ═══════════════════════════════════════════════════════════════════════════════
//  CREATE STORY SCREEN
// ═══════════════════════════════════════════════════════════════════════════════

class CreateStoryScreen extends StatefulWidget {
  const CreateStoryScreen({super.key});
  @override
  State<CreateStoryScreen> createState() => _CreateStoryScreenState();
}

class _CreateStoryScreenState extends State<CreateStoryScreen> {
  final _ctrl = TextEditingController();
  File? _file;
  bool _loading = false;
  int _bgIndex = 0;
  bool _textMode = true;

  static const _bgColors = ['#1B5E20', '#0D47A1', '#4A148C', '#BF360C', '#006064', '#1A237E', '#F57F17', '#880E4F'];
  static const _bgLabels = ['Forêt 🌿', 'Océan 🌊', 'Violet 💜', 'Braise 🔥', 'Cyan 🩵', 'Nuit 🌙', 'Soleil ☀️', 'Rose 🌸'];

  Future<void> _pickImage() async {
    final f = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (f != null) setState(() { _file = File(f.path); _textMode = false; });
  }

  Future<void> _pickVideo() async {
    final f = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (f != null) setState(() { _file = File(f.path); _textMode = false; });
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    bool ok;
    if (_file != null) {
      ok = await StoryService.createMediaStory(file: _file!, caption: _ctrl.text.trim().isEmpty ? null : _ctrl.text.trim());
    } else {
      if (_ctrl.text.trim().isEmpty) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Écrivez quelque chose !'), backgroundColor: Colors.orange));
        return;
      }
      ok = await StoryService.createTextStory(content: _ctrl.text.trim(), backgroundColor: _bgColors[_bgIndex]);
    }
    setState(() => _loading = false);
    if (ok && mounted) Navigator.pop(context);
    else if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erreur lors de la publication'), backgroundColor: Colors.redAccent));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Créer une story', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        actions: [
          _loading
              ? const Padding(padding: EdgeInsets.all(14), child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)))
              : TextButton(onPressed: _submit, child: const Text('Publier', style: TextStyle(color: Color(0xFF66BB6A), fontWeight: FontWeight.bold, fontSize: 15))),
        ],
      ),
      body: Column(children: [
        // Preview
        Expanded(child: _file != null
            ? ClipRRect(child: Image.file(_file!, fit: BoxFit.contain, width: double.infinity))
            : Container(
                decoration: BoxDecoration(gradient: LinearGradient(
                  colors: [_hex(_bgColors[_bgIndex]), _hex(_bgColors[_bgIndex]).withValues(alpha: 0.5), Colors.black],
                  begin: Alignment.topCenter, end: Alignment.bottomCenter)),
                child: Center(child: _ctrl.text.isEmpty
                    ? Text('Écrivez votre message...', style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 18))
                    : Text(_ctrl.text, textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, shadows: [Shadow(color: Colors.black54, blurRadius: 8)]))),
              )),

        // Controls
        Container(color: const Color(0xFF111111), padding: const EdgeInsets.all(12), child: Column(children: [
          // Text input
          TextField(
            controller: _ctrl,
            style: const TextStyle(color: Colors.white),
            maxLines: 3,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Votre message... 🏕️',
              hintStyle: const TextStyle(color: Colors.white38),
              filled: true, fillColor: Colors.white10,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
          const SizedBox(height: 10),

          // Background color selector (only for text mode)
          if (_file == null)
            SizedBox(height: 40, child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _bgColors.length,
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => setState(() { _bgIndex = i; _textMode = true; }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 36, height: 36, margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: _hex(_bgColors[i]), shape: BoxShape.circle,
                    border: Border.all(color: _bgIndex == i ? Colors.white : Colors.transparent, width: 3),
                  ),
                ),
              ),
            )),

          const SizedBox(height: 10),

          // Media buttons
          Row(children: [
            Expanded(child: _Btn(icon: Icons.photo_library_rounded, label: 'Photo', onTap: _pickImage)),
            const SizedBox(width: 10),
            Expanded(child: _Btn(icon: Icons.videocam_rounded, label: 'Vidéo', onTap: _pickVideo)),
            if (_file != null) ...[
              const SizedBox(width: 10),
              Expanded(child: _Btn(icon: Icons.close_rounded, label: 'Retirer', onTap: () => setState(() { _file = null; _textMode = true; }), color: Colors.redAccent)),
            ],
          ]),
        ])),
      ]),
    );
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
}

class _Btn extends StatelessWidget {
  final IconData icon; final String label; final VoidCallback onTap; final Color color;
  const _Btn({required this.icon, required this.label, required this.onTap, this.color = const Color(0xFF2E7D32)});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: Colors.white, size: 18),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
      ]),
    ),
  );
}
