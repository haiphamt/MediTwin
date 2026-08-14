class CommunityPost {
  final String id;
  final String authorName;
  final String authorRole;
  final String time;
  final String tag; // "Hỏi đáp" or "Chia sẻ"
  final String title;
  final String content;
  final int likes;
  final bool isLiked;
  final List<String> comments;

  CommunityPost({
    required this.id,
    required this.authorName,
    required this.authorRole,
    required this.time,
    required this.tag,
    required this.title,
    required this.content,
    required this.likes,
    this.isLiked = false,
    required this.comments,
  });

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
    List<String>? comments,
  }) {
    return CommunityPost(
      id: id ?? this.id,
      authorName: authorName ?? this.authorName,
      authorRole: authorRole ?? this.authorRole,
      time: time ?? this.time,
      tag: tag ?? this.tag,
      title: title ?? this.title,
      content: content ?? this.content,
      likes: likes ?? this.likes,
      isLiked: isLiked ?? this.isLiked,
      comments: comments ?? this.comments,
    );
  }
}
