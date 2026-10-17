import '../entities/forum_entities.dart';

abstract class ForumRepository {
  Future<List<Topic>> getTopics();
  Future<Post> createPost(String topicID, String title, String content);
  Future<void> toggleLike(String postID);
  Future<List<Post>> getPosts({
    String filter = 'all',
    String query = '',
    int offset = 0,
    int limit = 30,
  });
  Future<Post> getPostDetails(String postID);
  Future<List<Comment>> getComments(String postID);
  Future<Comment> submitComment(
    String postID,
    String content, {
    String? parentCommentID,
  });
}
