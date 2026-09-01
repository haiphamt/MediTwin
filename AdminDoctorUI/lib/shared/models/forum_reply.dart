class ForumReply {
  final String id;
  final String postId;
  final String authorId;
  final String authorName;
  final String content;
  final bool isVerifiedDoctor;
  final DateTime createdAt;

  const ForumReply({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.authorName,
    required this.content,
    this.isVerifiedDoctor = false,
    required this.createdAt,
  });
}
