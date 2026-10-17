import '../../../../core/network/community_api.dart';
import '../../domain/entities/forum_entities.dart';
import '../../domain/repositories/forum_repository.dart';

class ForumRepositoryImpl implements ForumRepository {
  final CommunityApi api;
  ForumRepositoryImpl({required this.api});

  static Post parsePost(Map<String, dynamic> json) {
    final author = json['author'] as Map<String, dynamic>;
    return Post(
      postID: json['id'] as String,
      authorUserID: author['id'] as String,
      authorName: author['display_name'] as String,
      authorRole: author['role'] as String,
      isAuthorVerified: author['is_verified_doctor'] == true,
      topicID: json['topic_id'] as String,
      topicName: json['topic_name'] as String,
      postType: author['is_verified_doctor'] == true ? 'article' : 'question',
      title: json['title'] as String,
      content: json['content'] as String,
      status: 'active',
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      updatedAt: DateTime.parse(json['updated_at'] as String).toLocal(),
      commentCount: (json['comments_count'] as num).toInt(),
      hasDoctorReply: json['is_answered'] == true,
      isAnsweredByMe: json['is_answered_by_me'] == true,
      likesCount: (json['likes_count'] as num?)?.toInt() ?? 0,
      likedByMe: json['liked_by_me'] == true,
    );
  }

  static Comment parseComment(Map<String, dynamic> json) {
    final author = json['author'] as Map<String, dynamic>;
    return Comment(
      commentID: json['id'] as String,
      postID: json['post_id'] as String,
      authorUserID: author['id'] as String,
      authorName: author['display_name'] as String,
      authorRole: author['role'] as String,
      isAuthorVerified: author['is_verified_doctor'] == true,
      parentCommentID: json['parent_comment_id'] as String?,
      content: json['content'] as String,
      isAcceptedAnswer: false,
      status: 'active',
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    );
  }

  @override
  Future<List<Post>> getPosts({
    String filter = 'all',
    String query = '',
    int offset = 0,
    int limit = 30,
  }) async {
    final data =
        await api.get(
              '/forum/posts',
              query: {
                'filter': filter,
                'q': query,
                'offset': '$offset',
                'limit': '$limit',
              },
            )
            as List;
    return data.map((item) => parsePost(item as Map<String, dynamic>)).toList();
  }

  @override
  Future<Post> getPostDetails(String postID) async {
    return parsePost(
      await api.get('/forum/posts/$postID') as Map<String, dynamic>,
    );
  }

  @override
  Future<List<Comment>> getComments(String postID) async {
    final data = await api.get('/forum/posts/$postID/comments') as List;
    final comments = data
        .map((item) => parseComment(item as Map<String, dynamic>))
        .toList();
    final ids = comments.map((comment) => comment.commentID).toSet();
    List<Comment> children(String? parent, Set<String> ancestors) => comments
        .where(
          (comment) =>
              comment.parentCommentID == parent &&
              !ancestors.contains(comment.commentID),
        )
        .map(
          (comment) => comment.copyWith(
            replies: children(comment.commentID, {
              ...ancestors,
              comment.commentID,
            }),
          ),
        )
        .toList();
    return comments
        .where(
          (comment) =>
              comment.parentCommentID == null ||
              !ids.contains(comment.parentCommentID),
        )
        .map(
          (comment) => comment.copyWith(
            replies: children(comment.commentID, {comment.commentID}),
          ),
        )
        .toList();
  }

  @override
  Future<Comment> submitComment(
    String postID,
    String content, {
    String? parentCommentID,
  }) async {
    return parseComment(
      await api.post('/forum/posts/$postID/comments', {
            'content': content.trim(),
            'parent_comment_id': ?parentCommentID,
          })
          as Map<String, dynamic>,
    );
  }

  @override
  Future<List<Topic>> getTopics() async {
    final data = await api.get('/forum/topics') as List;
    return data
        .map(
          (item) => Topic(
            topicID: item['id'] as String,
            topicName: item['name'] as String,
            description: item['description'] as String? ?? '',
          ),
        )
        .toList();
  }

  @override
  Future<Post> createPost(String topicID, String title, String content) async =>
      parsePost(
        await api.post('/forum/posts', {
              'topic_id': topicID,
              'title': title.trim(),
              'content': content.trim(),
            })
            as Map<String, dynamic>,
      );

  @override
  Future<void> toggleLike(String postID) async {
    await api.post('/forum/posts/$postID/like');
  }
}
