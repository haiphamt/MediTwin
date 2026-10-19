import 'community_models.dart';
export 'community_models.dart';

class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.authorName,
    required this.authorRole,
    required this.time,
    required this.tag,
    required this.title,
    required this.content,
    required this.likes,
    this.authorId = '',
    this.topicId = '',
    this.isLiked = false,
    this.isVerifiedDoctor = false,
    this.isAnswered = false,
    this.canDelete = false,
    this.comments = const [],
    this._commentCount,
  });
  final String id;
  final String authorId;
  final String authorName;
  final String authorRole;
  final String time;
  final String topicId;
  final String tag;
  final String title;
  final String content;
  final int likes;
  final bool isLiked;
  final bool isVerifiedDoctor;
  final bool isAnswered;
  final bool canDelete;
  final List<CommunityComment> comments;
  final int? _commentCount;
  int get commentCount => _commentCount ?? comments.length;
  factory CommunityPost.fromJson(Map<String, dynamic> json) {
    final author = json['author'] as Map<String, dynamic>;
    return CommunityPost(
      id: json['id'] as String,
      authorId: author['id'] as String,
      authorName: author['display_name'] as String,
      authorRole: author['is_verified_doctor'] == true
          ? 'Bác sĩ'
          : 'Thành viên',
      time: communityTime(communityDate(json['created_at'])),
      topicId: json['topic_id'] as String,
      tag: json['topic_name'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      likes: (json['likes_count'] as num).toInt(),
      isLiked: json['liked_by_me'] == true,
      isVerifiedDoctor: author['is_verified_doctor'] == true,
      isAnswered: json['is_answered'] == true,
      canDelete: json['can_delete'] == true,
      commentCount: (json['comments_count'] as num?)?.toInt(),
    );
  }
  CommunityPost copyWith({
    String? id,
    String? authorName,
    String? authorRole,
    String? time,
    String? tag,
    String? title,
    String? content,
    int? likes,
    bool? isLiked,
    List<CommunityComment>? comments,
    int? commentCount,
  }) => CommunityPost(
    id: id ?? this.id,
    authorId: authorId,
    authorName: authorName ?? this.authorName,
    authorRole: authorRole ?? this.authorRole,
    time: time ?? this.time,
    topicId: topicId,
    tag: tag ?? this.tag,
    title: title ?? this.title,
    content: content ?? this.content,
    likes: likes ?? this.likes,
    isLiked: isLiked ?? this.isLiked,
    isVerifiedDoctor: isVerifiedDoctor,
    isAnswered: isAnswered,
    canDelete: canDelete,
    comments: comments ?? this.comments,
    commentCount:
        commentCount ?? (comments == null ? _commentCount : comments.length),
  );
}
