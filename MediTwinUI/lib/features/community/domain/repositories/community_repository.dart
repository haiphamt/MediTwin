import '../models/community_post_model.dart';

abstract class CommunityRepository {
  Future<List<CommunityTopic>> getTopics();
  Future<List<CommunityPost>> getPosts({
    String? query,
    String? topicId,
    String filter = 'all',
    int offset = 0,
    int limit = 30,
  });
  Future<CommunityPost> getPost(String id);
  Future<CommunityPost> createPost({
    required String topicId,
    required String title,
    required String content,
  });
  Future<void> deletePost(String id);
  Future<CommunityComment> addComment(String postId, String content);
  Future<void> toggleLike(String postId);
  Future<void> reportPost(String postId, String reason);
  Future<void> reportComment(String id, String reason) =>
      throw UnimplementedError();
  Future<void> deleteComment(String id) => throw UnimplementedError();
  Future<void> editComment(String id, String content) =>
      throw UnimplementedError();
  Future<void> editPost(
    String id, {
    required String title,
    required String content,
  }) => throw UnimplementedError();
  Future<List<CommunityDoctor>> getDoctors();
  Future<List<CommunityConversation>> getConversations();
  Future<CommunityConversation> getConversation(String id);
  Future<CommunityConversation> startConversation(
    String doctorId, {
    String? initialMessage,
  });
  Future<void> respondToConversation(String id, bool accept);
  Future<List<CommunityMessage>> getMessages(
    String conversationId, {
    DateTime? before,
    int limit = 100,
  });
  Future<CommunityMessage> sendMessage(
    String conversationId,
    String content, {
    String? attachmentType,
    String? attachmentId,
  });
  Future<void> markRead(String conversationId);
  Future<List<CommunityAttachment>> getAttachments();
  Stream<Map<String, dynamic>> watchEvents();
  void dispose() {}
}
