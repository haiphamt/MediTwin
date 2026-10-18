import '../../domain/entities/forum_entities.dart';
import '../../domain/repositories/forum_repository.dart';

class ForumRepositoryMockImpl implements ForumRepository {
  @override
  Future<List<Topic>> getTopics() async => [
    for (final post in _posts)
      Topic(topicID: post.topicID, topicName: post.topicName, description: ''),
  ];

  @override
  Future<Post> createPost(String topicID, String title, String content) async {
    final topic = (await getTopics()).firstWhere(
      (item) => item.topicID == topicID,
    );
    final post = Post(
      postID: 'post_${DateTime.now().microsecondsSinceEpoch}',
      authorUserID: currentUserID,
      authorName: 'Bác sĩ',
      authorRole: 'doctor',
      isAuthorVerified: true,
      topicID: topicID,
      topicName: topic.topicName,
      postType: 'article',
      title: title,
      content: content,
      status: 'active',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      commentCount: 0,
      hasDoctorReply: false,
      isAnsweredByMe: false,
    );
    _posts.insert(0, post);
    return post;
  }

  @override
  Future<void> toggleLike(String postID) async {}
  final String currentUserID;

  ForumRepositoryMockImpl({required this.currentUserID});

  // Mock database
  final List<Post> _posts = [
    Post(
      postID: 'p1',
      authorUserID: 'user_1',
      authorName: 'Nguyễn Văn Bệnh Nhân',
      authorRole: 'patient',
      isAuthorVerified: false,
      topicID: 't1',
      topicName: 'Tim mạch',
      postType: 'question',
      title: 'Huyết áp 140/90 có nguy hiểm không?',
      content:
          'Chào các bác sĩ, dạo này tôi đo huyết áp thường xuyên ở mức 140/90. Thỉnh thoảng có hơi đau đầu nhẹ. Tôi có cần đi khám ngay không ạ?',
      status: 'active',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
      commentCount: 0,
      hasDoctorReply: false,
      isAnsweredByMe: false,
    ),
    Post(
      postID: 'p2',
      authorUserID: 'user_2',
      authorName: 'Trần Thị Thu',
      authorRole: 'patient',
      isAuthorVerified: false,
      topicID: 't2',
      topicName: 'Da liễu',
      postType: 'question',
      title: 'Bé nhà tôi bị mẩn đỏ ngứa khắp người',
      content:
          'Bé 3 tuổi, hôm qua ăn hải sản xong sáng nay nổi mẩn đỏ rất ngứa. Tôi đã bôi thuốc mỡ nhưng không đỡ. Xin bác sĩ tư vấn.',
      status: 'active',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 5)),
      commentCount: 3,
      hasDoctorReply: true,
      isAnsweredByMe: false,
    ),
    Post(
      postID: 'p3',
      authorUserID: 'user_3',
      authorName: 'Lê Hoàng Tâm',
      authorRole: 'patient',
      isAuthorVerified: false,
      topicID: 't3',
      topicName: 'Tiêu hóa',
      postType: 'discussion',
      title: 'Kinh nghiệm sống chung với đau dạ dày',
      content:
          'Chào mọi người, tôi bị đau dạ dày mãn tính 5 năm nay. Đã thử nhiều cách nhưng hay tái phát...',
      status: 'active',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      commentCount: 5,
      hasDoctorReply: true,
      isAnsweredByMe: true, // Mock logic: handled by me
    ),
  ];

  final List<Comment> _comments = [
    // Comments for p2
    Comment(
      commentID: 'c1',
      postID: 'p2',
      authorUserID: 'doctor_2',
      authorName: 'BS. Phạm Hữu Bình',
      authorRole: 'doctor',
      isAuthorVerified: true,
      content:
          'Chào bạn, khả năng cao bé bị dị ứng hải sản. Bạn nên ngừng ngay việc cho bé ăn các món liên quan và đưa bé đến cơ sở y tế gần nhất nếu có dấu hiệu khó thở.',
      isAcceptedAnswer: true,
      status: 'active',
      createdAt: DateTime.now().subtract(const Duration(hours: 20)),
    ),
    Comment(
      commentID: 'c2',
      postID: 'p2',
      authorUserID: 'user_2',
      authorName: 'Trần Thị Thu',
      authorRole: 'patient',
      isAuthorVerified: false,
      parentCommentID: 'c1',
      content: 'Dạ cảm ơn bác sĩ, bé nhà em chỉ nổi mẩn chứ không khó thở ạ.',
      isAcceptedAnswer: false,
      status: 'active',
      createdAt: DateTime.now().subtract(const Duration(hours: 19)),
    ),
    Comment(
      commentID: 'c3',
      postID: 'p2',
      authorUserID: 'doctor_2',
      authorName: 'BS. Phạm Hữu Bình',
      authorRole: 'doctor',
      isAuthorVerified: true,
      parentCommentID: 'c2',
      content:
          'Vậy bạn có thể mua thuốc kháng histamin cho bé uống tạm theo liều lượng chỉ định của dược sĩ nhé.',
      isAcceptedAnswer: false,
      status: 'active',
      createdAt: DateTime.now().subtract(const Duration(hours: 18)),
    ),
    // Comments for p3
    Comment(
      commentID: 'c4',
      postID: 'p3',
      authorUserID: 'doctor_1',
      authorName: 'BS. Đang Test',
      authorRole: 'doctor',
      isAuthorVerified: true,
      content:
          'Chào bạn, chế độ ăn uống đóng vai trò rất quan trọng, bạn nên hạn chế đồ cay nóng và stress.',
      isAcceptedAnswer: false,
      status: 'active',
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
    ),
    Comment(
      commentID: 'c5',
      postID: 'p3',
      authorUserID: 'user_4',
      authorName: 'Vũ Đức Duy',
      authorRole: 'patient',
      isAuthorVerified: false,
      parentCommentID: 'c4',
      content: 'Bác sĩ cho em hỏi nội soi dạ dày có đau không ạ?',
      isAcceptedAnswer: false,
      status: 'active',
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 1)),
    ),
  ];

  @override
  Future<List<Post>> getPosts({
    String filter = 'all',
    String query = '',
    int offset = 0,
    int limit = 30,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return _posts
        .where(
          (post) =>
              (filter == 'all' ||
                  (filter == 'unanswered' && !post.hasDoctorReply) ||
                  (filter == 'answered' && post.hasDoctorReply)) &&
              '${post.title} ${post.content} ${post.topicName} ${post.authorName}'
                  .toLowerCase()
                  .contains(query.toLowerCase()),
        )
        .skip(offset)
        .take(limit)
        .toList();
  }

  @override
  Future<Post> getPostDetails(String postID) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _posts.firstWhere((p) => p.postID == postID);
  }

  @override
  Future<List<Comment>> getComments(String postID) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final postComments = _comments.where((c) => c.postID == postID).toList();

    // Nest comments
    List<Comment> rootComments = [];
    Map<String, List<Comment>> repliesMap = {};

    for (var c in postComments) {
      if (c.parentCommentID == null) {
        rootComments.add(c);
      } else {
        if (repliesMap[c.parentCommentID!] == null) {
          repliesMap[c.parentCommentID!] = [];
        }
        repliesMap[c.parentCommentID!]!.add(c);
      }
    }

    Comment attachReplies(Comment comment, int depth) {
      if (repliesMap.containsKey(comment.commentID)) {
        List<Comment> children = repliesMap[comment.commentID]!
            .map((child) => attachReplies(child, depth + 1))
            .toList();
        return comment.copyWith(replies: children);
      }
      return comment;
    }

    List<Comment> nestedComments = rootComments
        .map((root) => attachReplies(root, 0))
        .toList();

    // Sort accepted answer first
    nestedComments.sort((a, b) {
      if (a.isAcceptedAnswer && !b.isAcceptedAnswer) return -1;
      if (!a.isAcceptedAnswer && b.isAcceptedAnswer) return 1;
      return b.createdAt.compareTo(a.createdAt); // newest first
    });

    return nestedComments;
  }

  @override
  Future<Comment> submitComment(
    String postID,
    String content, {
    String? parentCommentID,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final newComment = Comment(
      commentID: DateTime.now().millisecondsSinceEpoch.toString(),
      postID: postID,
      authorUserID: currentUserID,
      authorName: 'Bác sĩ Hiện Tại', // Mock name
      authorRole: 'doctor',
      isAuthorVerified: true,
      parentCommentID: parentCommentID,
      content: content,
      isAcceptedAnswer: false,
      status: 'active',
      createdAt: DateTime.now(),
    );
    _comments.add(newComment);

    // update post states if needed
    final postIndex = _posts.indexWhere((p) => p.postID == postID);
    if (postIndex != -1) {
      final p = _posts[postIndex];
      _posts[postIndex] = Post(
        postID: p.postID,
        authorUserID: p.authorUserID,
        authorName: p.authorName,
        authorRole: p.authorRole,
        isAuthorVerified: p.isAuthorVerified,
        topicID: p.topicID,
        topicName: p.topicName,
        postType: p.postType,
        title: p.title,
        content: p.content,
        status: p.status,
        createdAt: p.createdAt,
        updatedAt: p.updatedAt,
        commentCount: p.commentCount + 1,
        hasDoctorReply: true,
        isAnsweredByMe: true,
      );
    }

    return newComment;
  }
}
