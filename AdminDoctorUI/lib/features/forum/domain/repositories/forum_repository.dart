import '../entities/forum_entities.dart';

abstract class ForumRepository {
  Future<List<Post>> getPosts({String filter = 'all'});
  Future<Post> getPostDetails(String postID);
  Future<List<Comment>> getComments(String postID);
  Future<Comment> submitComment(
    String postID,
    String content, {
    String? parentCommentID,
  });
}
