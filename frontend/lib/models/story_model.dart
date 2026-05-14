class StoryModel {
  final int id;
  final int userId;
  final String authorName;
  final String? authorAvatar;
  final String? content;
  final String? mediaUrl;
  final String mediaType; // 'text' | 'image' | 'video'
  final String backgroundColor;
  final int duration;
  final int reactionsCount;
  final int repliesCount;
  final int viewsCount;
  final String? myReaction;
  final bool iViewed;
  final DateTime createdAt;
  final DateTime expiresAt;

  const StoryModel({
    required this.id,
    required this.userId,
    required this.authorName,
    this.authorAvatar,
    this.content,
    this.mediaUrl,
    required this.mediaType,
    required this.backgroundColor,
    required this.duration,
    required this.reactionsCount,
    required this.repliesCount,
    required this.viewsCount,
    this.myReaction,
    required this.iViewed,
    required this.createdAt,
    required this.expiresAt,
  });

  factory StoryModel.fromJson(Map<String, dynamic> json) => StoryModel(
        id: json['id'] ?? 0,
        userId: json['user_id'] ?? 0,
        authorName: json['author_name'] ?? 'Utilisateur',
        authorAvatar: json['author_avatar'],
        content: json['content'],
        mediaUrl: json['media_url'],
        mediaType: json['media_type'] ?? 'text',
        backgroundColor: json['background_color'] ?? '#2E7D32',
        duration: int.tryParse(json['duration']?.toString() ?? '5') ?? 5,
        reactionsCount:
            int.tryParse(json['reactions_count']?.toString() ?? '0') ?? 0,
        repliesCount:
            int.tryParse(json['replies_count']?.toString() ?? '0') ?? 0,
        viewsCount:
            int.tryParse(json['views_count']?.toString() ?? '0') ?? 0,
        myReaction: json['my_reaction'] as String?,
        iViewed: (json['i_viewed'] ?? 0) > 0,
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
            : DateTime.now(),
        expiresAt: json['expires_at'] != null
            ? DateTime.tryParse(json['expires_at'].toString()) ?? DateTime.now()
            : DateTime.now(),
      );

  bool get isVideo => mediaType == 'video';
  bool get isImage => mediaType == 'image';
  bool get isText => mediaType == 'text';

  /// Human-readable elapsed time
  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inSeconds < 60) return 'À l\'instant';
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours} h';
    return '${createdAt.day}/${createdAt.month}';
  }

  /// Remaining time before expiry
  String get remainingTime {
    final diff = expiresAt.difference(DateTime.now());
    if (diff.isNegative) return 'Expiré';
    if (diff.inHours >= 1) return 'Expire dans ${diff.inHours}h';
    return 'Expire dans ${diff.inMinutes}min';
  }

  StoryModel copyWith({String? myReaction, bool clearMyReaction = false, int? reactionsCount}) =>
      StoryModel(
        id: id,
        userId: userId,
        authorName: authorName,
        authorAvatar: authorAvatar,
        content: content,
        mediaUrl: mediaUrl,
        mediaType: mediaType,
        backgroundColor: backgroundColor,
        duration: duration,
        reactionsCount: reactionsCount ?? this.reactionsCount,
        repliesCount: repliesCount,
        viewsCount: viewsCount,
        myReaction: clearMyReaction ? null : (myReaction ?? this.myReaction),
        iViewed: iViewed,
        createdAt: createdAt,
        expiresAt: expiresAt,
      );
}

class StoryReply {
  final int id;
  final int storyId;
  final int userId;
  final String authorName;
  final String? authorAvatar;
  final String content;
  final DateTime createdAt;

  const StoryReply({
    required this.id,
    required this.storyId,
    required this.userId,
    required this.authorName,
    this.authorAvatar,
    required this.content,
    required this.createdAt,
  });

  factory StoryReply.fromJson(Map<String, dynamic> json) => StoryReply(
        id: json['id'] ?? 0,
        storyId: json['story_id'] ?? 0,
        userId: json['user_id'] ?? 0,
        authorName: json['author_name'] ?? 'Utilisateur',
        authorAvatar: json['author_avatar'],
        content: json['content'] ?? '',
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
            : DateTime.now(),
      );
}
