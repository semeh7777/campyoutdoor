import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:pfe_app/config/api_config.dart';
import 'package:pfe_app/models/post_model.dart';
import 'package:pfe_app/provider/auth_provider.dart';
import 'package:pfe_app/services/post_service.dart';
import 'package:pfe_app/widgets/app_video_player.dart';
import 'package:pfe_app/screens/profile/other_user_profile.dart';
import 'package:pfe_app/screens/userScreens/stories_screen.dart';

class ExperiencesFeedScreen extends StatefulWidget {
  const ExperiencesFeedScreen({super.key});
  @override
  State<ExperiencesFeedScreen> createState() => _ExperiencesFeedScreenState();
}

class _ExperiencesFeedScreenState extends State<ExperiencesFeedScreen> {
  List<PostModel> _posts = [];
  bool _loading = true;
  int _refreshCount = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { 
      _loading = true;
      _refreshCount++;
    });
    try {
      final posts = await PostService.fetchPosts();
      if (mounted) setState(() { _posts = posts; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg1 = isDark ? const Color(0xFF1B5E20) : const Color(0xFFA8D7AC);
    final bg2 = isDark ? const Color(0xFF121212) : Colors.white;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [bg1, bg2], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        ),
        child: SafeArea(
          child: Column(children: [
            _buildHeader(context, isDark),
            // ── Stories bar ──
            StoriesBanner(key: ValueKey(_refreshCount)),
            Divider(height: 1, color: Colors.green.shade100),
            Expanded(child: _loading ? const Center(child: CircularProgressIndicator(color: Color(0xFF2E7D32))) : _buildFeed(isDark)),
          ]),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF43A047)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(28), bottomRight: Radius.circular(28)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.landscape_rounded, color: Colors.white, size: 26),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Fil d\'expériences', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 19)),
              Text('Partagez vos aventures outdoor 🏕️', style: TextStyle(color: Colors.white70, fontSize: 11)),
            ]),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _load,
            tooltip: 'Actualiser',
          ),
        ]),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF1B5E20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(vertical: 11),
              elevation: 0,
            ),
            icon: const Icon(Icons.add_photo_alternate_rounded, size: 20),
            label: const Text('Partager une expérience', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const _CreatePostScreen()));
              _load();
            },
          ),
        ),
      ]),
    );
  }

  Widget _buildFeed(bool isDark) {
    if (_posts.isEmpty) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.photo_library_rounded, size: 72, color: Colors.green.shade300),
        const SizedBox(height: 16),
        Text('Aucune publication pour l\'instant', style: TextStyle(color: isDark ? Colors.white70 : Colors.black54, fontSize: 16)),
        const SizedBox(height: 8),
        const Text('Soyez le premier à partager !', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
      ]));
    }
    return RefreshIndicator(
      color: const Color(0xFF2E7D32),
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 100, top: 12),
        itemCount: _posts.length,
        itemBuilder: (_, i) => _PostCard(
          post: _posts[i],
          onReacted: (updated) => setState(() => _posts[i] = updated),
          onDeleted: () => setState(() => _posts.removeAt(i)),
        ),
      ),
    );
  }
}

// ─────────────────────────── POST CARD ─────────────────────────────────────

class _PostCard extends StatefulWidget {
  final PostModel post;
  final ValueChanged<PostModel> onReacted;
  final VoidCallback onDeleted;
  const _PostCard({required this.post, required this.onReacted, required this.onDeleted});
  @override
  State<_PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<_PostCard> {
  bool _showReactions = false;

  static const _reactions = {
    'like': {'emoji': '👍', 'color': Color(0xFF1565C0)},
    'love': {'emoji': '❤️', 'color': Color(0xFFE53935)},
    'haha': {'emoji': '😂', 'color': Color(0xFFF9A825)},
    'wow': {'emoji': '😮', 'color': Color(0xFFF9A825)},
    'sad': {'emoji': '😢', 'color': Color(0xFFF9A825)},
  };

  Future<void> _react(String type) async {
    setState(() => _showReactions = false);
    try {
      final result = await PostService.reactToPost(widget.post.id, type);
      PostModel updated;
      if (result['action'] == 'removed') {
        updated = widget.post.copyWith(
          reactionsCount: (widget.post.reactionsCount - 1).clamp(0, 999999),
          clearMyReaction: true,
        );
      } else if (result['action'] == 'updated') {
        updated = widget.post.copyWith(myReaction: type);
      } else {
        updated = widget.post.copyWith(
          reactionsCount: widget.post.reactionsCount + 1,
          myReaction: type,
        );
      }
      widget.onReacted(updated);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final currentUserId = context.read<AuthProvider>().user?.id;
    final post = widget.post;
    final myReaction = post.myReaction;
    final reactionInfo = myReaction != null ? _reactions[myReaction] : null;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 8, 8),
          child: Row(children: [
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OtherUserProfile(userId: post.userId))),
              child: CircleAvatar(
                radius: 22,
                backgroundColor: const Color(0xFF2E7D32),
                backgroundImage: post.authorAvatar != null ? NetworkImage(ApiConfig.normalizeUrl(post.authorAvatar!)) : null,
                child: post.authorAvatar == null ? Text(post.authorName.isNotEmpty ? post.authorName[0].toUpperCase() : 'U', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)) : null,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OtherUserProfile(userId: post.userId))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(post.authorName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text(post.timeAgo, style: TextStyle(color: isDark ? Colors.white54 : Colors.grey, fontSize: 11)),
              ]),
            )),
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert_rounded, color: isDark ? Colors.white54 : Colors.grey, size: 22),
              onSelected: (val) async {
                if (val == 'hide') {
                  final ok = await PostService.hidePost(post.id);
                  if (ok) widget.onDeleted();
                } else if (val == 'delete') {
                  final ok = await PostService.deletePost(post.id);
                  if (ok) widget.onDeleted();
                } else if (val == 'edit') {
                  _showEditDialog(context, post);
                }
              },
              itemBuilder: (ctx) => [
                const PopupMenuItem(value: 'hide', child: Row(children: [Icon(Icons.visibility_off_rounded, size: 18), SizedBox(width: 10), Text('Masquer')])),
                if (currentUserId == post.userId) ...[
                  const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_rounded, size: 18, color: Colors.blue), SizedBox(width: 10), Text('Modifier')])),
                  const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red), SizedBox(width: 10), Text('Supprimer', style: TextStyle(color: Colors.red))])),
                ],
              ],
            ),
          ]),
        ),

        // Content
        if (post.content.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(post.content, style: TextStyle(fontSize: 14, height: 1.5, color: isDark ? Colors.white : const Color(0xFF1A1A1A))),
          ),

        // Media
        if (post.media.isNotEmpty) ...[
          const SizedBox(height: 10),
          _MediaGrid(media: post.media),
        ],

        // Counts
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
          child: Row(children: [
            if (post.reactionsCount > 0) ...[
              const Text('👍', style: TextStyle(fontSize: 13)),
              const SizedBox(width: 4),
              Text('${post.reactionsCount}', style: TextStyle(color: isDark ? Colors.white54 : Colors.grey, fontSize: 12)),
            ],
            const Spacer(),
            if (post.commentsCount > 0)
              Text('${post.commentsCount} commentaire${post.commentsCount > 1 ? 's' : ''}', style: TextStyle(color: isDark ? Colors.white54 : Colors.grey, fontSize: 12)),
          ]),
        ),

        Divider(color: isDark ? Colors.white12 : Colors.grey.shade200, height: 1),

        // Action buttons
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Row(children: [
            // Like / Reaction button
            Expanded(child: GestureDetector(
              onTap: () => _react('like'),
              onLongPress: () => setState(() => _showReactions = !_showReactions),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(reactionInfo != null ? reactionInfo['emoji'] as String : '👍', style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 6),
                  Text(
                    myReaction != null ? _capitalize(myReaction) : 'J\'aime',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: reactionInfo != null ? reactionInfo['color'] as Color : (isDark ? Colors.white70 : Colors.grey.shade700),
                    ),
                  ),
                ]),
              ),
            )),

            // Reaction picker
            if (_showReactions)
              Container(
                decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 10)]),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(mainAxisSize: MainAxisSize.min, children: _reactions.entries.map((e) => GestureDetector(
                  onTap: () => _react(e.key),
                  child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Text(e.value['emoji'] as String, style: const TextStyle(fontSize: 24))),
                )).toList()),
              ),

            // Comment button
            Expanded(child: TextButton.icon(
              icon: Icon(Icons.chat_bubble_outline_rounded, size: 18, color: isDark ? Colors.white70 : Colors.grey.shade700),
              label: Text('Commenter', style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : Colors.grey.shade700)),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _CommentsScreen(post: widget.post))).then((_) {
                // Refresh comment count
              }),
            )),
          ]),
        ),
      ]),
    );
  }

  String _capitalize(String s) => s.isNotEmpty ? '${s[0].toUpperCase()}${s.substring(1)}' : s;

  void _showEditDialog(BuildContext context, PostModel post) {
    final ctrl = TextEditingController(text: post.content);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Modifier la publication'),
        content: TextField(
          controller: ctrl,
          maxLines: 4,
          decoration: const InputDecoration(hintText: 'Votre message...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32), foregroundColor: Colors.white),
            onPressed: () async {
              final ok = await PostService.updatePost(post.id, ctrl.text.trim());
              if (ok && mounted) {
                widget.onReacted(post.copyWithContent(ctrl.text.trim()));
                Navigator.pop(ctx);
              }
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────── MEDIA GRID ────────────────────────────────────

class _MediaGrid extends StatelessWidget {
  final List<PostMedia> media;
  const _MediaGrid({required this.media});

  @override
  Widget build(BuildContext context) {
    if (media.length == 1) {
      return _MediaItem(item: media[0], height: 240);
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: media.length.clamp(0, 4),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 1, mainAxisSpacing: 2, crossAxisSpacing: 2),
      itemBuilder: (_, i) => _MediaItem(item: media[i], height: 150),
    );
  }
}

class _MediaItem extends StatelessWidget {
  final PostMedia item;
  final double height;
  const _MediaItem({required this.item, required this.height});

  @override
  Widget build(BuildContext context) {
    final url = ApiConfig.normalizeUrl(item.mediaUrl);
    if (item.isVideo) {
      return AppVideoPlayer(videoUrl: url, height: height);
    }
    return SizedBox(
      height: height,
      child: Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: Colors.grey.shade200, child: const Icon(Icons.image_not_supported_rounded, color: Colors.grey))),
    );
  }
}

// ─────────────────────────── COMMENTS SCREEN ───────────────────────────────

class _CommentsScreen extends StatefulWidget {
  final PostModel post;
  const _CommentsScreen({required this.post});
  @override
  State<_CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<_CommentsScreen> {
  List<PostComment> _comments = [];
  bool _loading = true;
  final _ctrl = TextEditingController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final comments = await PostService.fetchComments(widget.post.id);
      if (mounted) setState(() { _comments = comments; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    setState(() => _sending = true);
    final comment = await PostService.addComment(widget.post.id, text);
    if (comment != null && mounted) {
      _ctrl.clear();
      setState(() { _comments.add(comment); _sending = false; });
    } else {
      setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentUserId = context.read<AuthProvider>().user?.id;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        title: const Text('Commentaires', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: Column(children: [
        Expanded(child: _loading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF2E7D32)))
            : _comments.isEmpty
                ? Center(child: Text('Aucun commentaire. Soyez le premier !', style: TextStyle(color: isDark ? Colors.white54 : Colors.grey)))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _comments.length,
                    itemBuilder: (_, i) {
                      final c = _comments[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
                        ),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: const Color(0xFF2E7D32),
                            backgroundImage: c.authorAvatar != null ? NetworkImage(ApiConfig.normalizeUrl(c.authorAvatar!)) : null,
                            child: c.authorAvatar == null ? Text(c.authorName.isNotEmpty ? c.authorName[0].toUpperCase() : 'U', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)) : null,
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              Text(c.authorName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              const Spacer(),
                              Text(c.createdAt.toString().substring(0, 10), style: TextStyle(color: isDark ? Colors.white38 : Colors.grey, fontSize: 11)),
                              if (currentUserId == c.userId)
                                GestureDetector(
                                  onTap: () async {
                                    final ok = await PostService.deleteComment(c.id);
                                    if (ok && mounted) setState(() => _comments.removeAt(i));
                                  },
                                  child: const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.close_rounded, size: 16, color: Colors.redAccent)),
                                ),
                            ]),
                            const SizedBox(height: 4),
                            Text(c.content, style: TextStyle(fontSize: 13, color: isDark ? Colors.white: const Color(0xFF1A1A1A), height: 1.4)),
                          ])),
                        ]),
                      );
                    },
                  )),
        Container(
          padding: EdgeInsets.only(left: 12, right: 12, top: 10, bottom: MediaQuery.of(context).viewInsets.bottom + 10),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, -2))],
          ),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                decoration: InputDecoration(
                  hintText: 'Écrire un commentaire...',
                  filled: true,
                  fillColor: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F5),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                maxLines: null,
              ),
            ),
            const SizedBox(width: 8),
            _sending
                ? const SizedBox(width: 40, height: 40, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF2E7D32)))
                : GestureDetector(
                    onTap: _send,
                    child: Container(
                      width: 44, height: 44,
                      decoration: const BoxDecoration(color: Color(0xFF2E7D32), shape: BoxShape.circle),
                      child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                    ),
                  ),
          ]),
        ),
      ]),
    );
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
}

// ─────────────────────────── CREATE POST SCREEN ────────────────────────────

class _CreatePostScreen extends StatefulWidget {
  const _CreatePostScreen();
  @override
  State<_CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<_CreatePostScreen> {
  final _ctrl = TextEditingController();
  final List<File> _files = [];
  bool _loading = false;

  Future<void> _pickMedia() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage();
    if (picked.isNotEmpty) setState(() => _files.addAll(picked.map((x) => File(x.path))));
  }

  Future<void> _pickVideo() async {
    final picker = ImagePicker();
    final picked = await picker.pickVideo(source: ImageSource.gallery);
    if (picked != null) setState(() => _files.add(File(picked.path)));
  }

  Future<void> _submit() async {
    if (_ctrl.text.trim().isEmpty && _files.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ajoutez du texte ou une photo.'), backgroundColor: Colors.orange));
      return;
    }
    setState(() => _loading = true);
    final ok = await PostService.createPost(content: _ctrl.text.trim(), mediaFiles: _files);
    setState(() => _loading = false);
    if (ok && mounted) Navigator.pop(context);
    else if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erreur lors de la publication.'), backgroundColor: Colors.redAccent));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = context.read<AuthProvider>().user;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        title: const Text('Nouvelle publication', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          _loading
              ? const Padding(padding: EdgeInsets.all(14), child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)))
              : TextButton(
                  onPressed: _submit,
                  child: const Text('Publier', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: const Color(0xFF2E7D32),
              child: Text(user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : 'U', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(user?.name ?? 'Utilisateur', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 2),
              const Row(children: [
                Icon(Icons.public_rounded, color: Color(0xFF2E7D32), size: 14),
                SizedBox(width: 4),
                Text('Publication publique', style: TextStyle(color: Color(0xFF2E7D32), fontSize: 12)),
              ]),
            ])),
          ]),
          const SizedBox(height: 14),
          TextField(
            controller: _ctrl,
            maxLines: 6,
            decoration: InputDecoration(
              hintText: 'Partagez votre expérience outdoor... 🏕️🥾🌄',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              filled: true,
              fillColor: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F5),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 14),
          if (_files.isNotEmpty) ...[
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _files.length,
                itemBuilder: (_, i) => Stack(children: [
                  Container(
                    width: 100, height: 100,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), image: DecorationImage(image: FileImage(_files[i]), fit: BoxFit.cover)),
                  ),
                  Positioned(top: 4, right: 12, child: GestureDetector(
                    onTap: () => setState(() => _files.removeAt(i)),
                    child: Container(decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle), padding: const EdgeInsets.all(2), child: const Icon(Icons.close_rounded, color: Colors.white, size: 14)),
                  )),
                ]),
              ),
            ),
            const SizedBox(height: 14),
          ],
          Row(children: [
            _MediaButton(icon: Icons.photo_library_rounded, label: 'Photos', onTap: _pickMedia),
            const SizedBox(width: 10),
            _MediaButton(icon: Icons.videocam_rounded, label: 'Vidéo', onTap: _pickVideo),
          ]),
        ]),
      ),
    );
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
}

class _MediaButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MediaButton({required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF1B5E20), Color(0xFF43A047)]),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: const Color(0xFF2E7D32).withValues(alpha: 0.35), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
        ]),
      ),
    );
  }
}
