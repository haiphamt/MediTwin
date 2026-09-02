class ReportedPostModel {
  final String id;
  final String type; // 'post' or 'reply'
  final String content;
  final String authorName;
  final String reportReason;

  ReportedPostModel({
    required this.id,
    required this.type,
    required this.content,
    required this.authorName,
    required this.reportReason,
  });
}
