import '../../domain/entities/chat_entities.dart';
import '../../domain/repositories/chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  @override
  Future<List<Conversation>> getConversations() async {
    throw UnimplementedError('API chưa sẵn sàng');
  }

  @override
  Future<Conversation> getConversationDetails(String conversationID) async {
    throw UnimplementedError('API chưa sẵn sàng');
  }

  @override
  Future<List<Message>> getMessages(String conversationID) async {
    throw UnimplementedError('API chưa sẵn sàng');
  }

  @override
  Future<Message> sendMessage(String conversationID, String content) async {
    throw UnimplementedError('API chưa sẵn sàng');
  }

  @override
  Future<List<PatientSearchResult>> searchPatients(String query) async {
    throw UnimplementedError('API chưa sẵn sàng');
  }

  @override
  Future<Conversation> startNewConversation(
    String recipientUserID,
    String initialMessage,
  ) async {
    throw UnimplementedError('API chưa sẵn sàng');
  }

  @override
  Future<void> simulatePatientResponse(
    String conversationID,
    bool accept,
  ) async {
    throw UnimplementedError('Chỉ dùng cho mock data');
  }
}
