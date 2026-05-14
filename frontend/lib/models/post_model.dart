class PostMedia {
  final int id;
  final int postId;
  final String mediaUrl;
  final String mediaType; // 'image' | 'video'

  const PostMedia({
    required this.id,
    required this.postId,
    required this.mediaUrl,
    required this.mediaType,
  });

  factory PostMedia.fromJson(Map<String, dynamic> json) => PostMedia(
        id: json['id'] ?? 0,
        postId: json['post_id'] ?? 0,
        mediaUrl: json['media_url'] ?? '',
        mediaType: json['media_type'] ?? 'image',
      );

  bool get isVideo => mediaType == 'video';
}

class PostComment {
  final int id;
  final int postId;
  final int userId;
  final String content;
  final String authorName;
  final String? authorAvatar;
  final DateTime createdAt;

  const PostComment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.content,
    required this.authorName,
    this.authorAvatar,
    required this.createdAt,
  });

  factory PostComment.fromJson(Map<String, dynamic> json) => PostComment(
        id: json['id'] ?? 0,
        postId: json['post_id'] ?? 0,
        userId: json['user_id'] ?? 0,
        content: json['content'] ?? '',
        authorName: json['author_name'] ?? 'Utilisateur',
        authorAvatar: json['author_avatar'],
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
            : DateTime.now(),
      );
}

class PostModel {
  final int id;
  final int userId;
  final String content;
  final String authorName;
  final String? authorAvatar;
  final List<PostMedia> media;
  final int reactionsCount;
  final int commentsCount;
  final String? myReaction; // null if no reaction
  final DateTime createdAt;

  const PostModel({
    required this.id,
    required this.userId,
    required this.content,
    required this.authorName,
    this.authorAvatar,
    required this.media,
    required this.reactionsCount,
    required this.commentsCount,
    this.myReaction,
    required this.createdAt,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) => PostModel(
        id: json['id'] ?? 0,
        userId: json['user_id'] ?? 0,
        content: json['content'] ?? '',
        authorName: json['author_name'] ?? 'Utilisateur',
        authorAvatar: json['author_avatar'],
        media: (json['media'] as List<dynamic>? ?? [])
            .map((m) => PostMedia.fromJson(m as Map<String, dynamic>))
            .toList(),
        reactionsCount: int.tryParse(json['reactions_count']?.toString() ?? '0') ?? 0,
        commentsCount: int.tryParse(json['comments_count']?.toString() ?? '0') ?? 0,
        myReaction: json['my_reaction'] as String?,
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
            : DateTime.now(),
      );

  PostModel copyWith({
    int? reactionsCount,
    int? commentsCount,
    String? myReaction,
    bool clearMyReaction = false,
  }) =>
      PostModel(
        id: id,
        userId: userId,
        content: content,
        authorName: authorName,
        authorAvatar: authorAvatar,
        media: media,
        reactionsCount: reactionsCount ?? this.reactionsCount,
        commentsCount: commentsCount ?? this.commentsCount,
        myReaction: clearMyReaction ? null : (myReaction ?? this.myReaction),
        createdAt: createdAt,
      );

  PostModel copyWithContent(String newContent) => PostModel(
        id: id,
        userId: userId,
        content: newContent,
        authorName: authorName,
        authorAvatar: authorAvatar,
        media: media,
        reactionsCount: reactionsCount,
        commentsCount: commentsCount,
        myReaction: myReaction,
        createdAt: createdAt,
      );

  /// Human-readable elapsed time
  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inSeconds < 60) return 'À l\'instant';
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours} h';
    if (diff.inDays < 7) return 'Il y a ${diff.inDays} j';
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }
}
