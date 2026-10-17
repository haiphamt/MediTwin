import '../entities/chat_entities.dart';

abstract class ChatRepository {
  Future<void> markAsRead(String conversationID);
  Future<List<Conversation>> getConversations();
  Future<Conversation> getConversationDetails(String conversationID);
  Future<List<Message>> getMessages(String conversationID, {DateTime? before});
  Future<Message> sendMessage(String conversationID, String content);
  Future<List<PatientSearchResult>> searchPatients(String query);
  Future<Conversation> startNewConversation(
    String recipientUserID,
    String initialMessage,
  );

  // For demo testing only
  Future<void> simulatePatientResponse(String conversationID, bool accept);
}
