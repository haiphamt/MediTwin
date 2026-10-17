class Topic {
  final String topicID;
  final String topicName;
  final String description;

  const Topic({
    required this.topicID,
    required this.topicName,
    required this.description,
  });
}

class Post {
  final String postID;
  final String authorUserID;
  final String authorName;
  final String? authorAvatar;
  final String authorRole;
  final bool isAuthorVerified;
  final String topicID;
  final String topicName;
  final String postType;
  final String title;
  final String content;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int commentCount;
  final bool hasDoctorReply;
  final bool isAnsweredByMe;
  final int likesCount;
  final bool likedByMe;

  const Post({
    required this.postID,
    required this.authorUserID,
    required this.authorName,
    this.authorAvatar,
    required this.authorRole,
    required this.isAuthorVerified,
    required this.topicID,
    required this.topicName,
    required this.postType,
    required this.title,
    required this.content,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.commentCount,
    required this.hasDoctorReply,
    required this.isAnsweredByMe,
    this.likesCount = 0,
    this.likedByMe = false,
  });
}

class Comment {
  final String commentID;
  final String postID;
  final String authorUserID;
  final String authorName;
  final String? authorAvatar;
  final String authorRole;
  final bool isAuthorVerified;
  final String? parentCommentID;
  final String content;
  final bool isAcceptedAnswer;
  final String status;
  final DateTime createdAt;

  // This is used for UI rendering logic to hold children comments.
  final List<Comment> replies;

  const Comment({
    required this.commentID,
    required this.postID,
    required this.authorUserID,
    required this.authorName,
    this.authorAvatar,
    required this.authorRole,
    required this.isAuthorVerified,
    this.parentCommentID,
    required this.content,
    required this.isAcceptedAnswer,
    required this.status,
    required this.createdAt,
    this.replies = const [],
  });

  Comment copyWith({List<Comment>? replies}) {
    return Comment(
      commentID: commentID,
      postID: postID,
      authorUserID: authorUserID,
      authorName: authorName,
      authorAvatar: authorAvatar,
      authorRole: authorRole,
      isAuthorVerified: isAuthorVerified,
      parentCommentID: parentCommentID,
      content: content,
      isAcceptedAnswer: isAcceptedAnswer,
      status: status,
      createdAt: createdAt,
      replies: replies ?? this.replies,
    );
  }
}
