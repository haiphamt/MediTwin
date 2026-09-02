import '../models/community_post_model.dart';

abstract class CommunityRepository {
  Future<List<CommunityPost>> getPosts();
  Future<void> addPost(CommunityPost post);
  Future<void> updatePost(CommunityPost post);
  Future<void> deletePost(String id);
  Future<void> addComment(String postId, String comment);
  Future<void> toggleLike(String postId);
}
