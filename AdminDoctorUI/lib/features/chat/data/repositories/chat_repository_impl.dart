import '../../../../core/network/community_api.dart';
import '../../domain/entities/chat_entities.dart';
import '../../domain/repositories/chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  final CommunityApi api;
  ChatRepositoryImpl({required this.api});

  static Message parseMessage(Map<String, dynamic> json) => Message(
    messageID: json['id'] as String,
    conversationID: json['conversation_id'] as String,
    senderUserID: json['sender_user_id'] as String,
    content: json['content'] as String,
    sentAt: DateTime.parse(json['created_at'] as String).toLocal(),
    isRead: json['read_at'] != null,
    attachmentType: json['attachment_type'] as String?,
    attachment: json['attachment'] as Map<String, dynamic>?,
  );

  Conversation parseConversation(Map<String, dynamic> json) {
    final partner = json['participant'] as Map<String, dynamic>;
    final initiator = json['initiated_by_user_id'] as String;
    final patientID = json['patient_user_id'] as String;
    final doctorID = json['doctor_user_id'] as String;
    final lastMessage = json['last_message'] as Map<String, dynamic>?;
    return Conversation(
      conversationID: json['id'] as String,
      initiatorUserID: initiator,
      recipientUserID: initiator == doctorID ? patientID : doctorID,
      status: json['status'] as String,
      sourceType: json['source_type'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      partnerName: partner['display_name'] as String,
      lastMessageContent: lastMessage?['content'] as String?,
      lastMessageAt: lastMessage == null
          ? null
          : DateTime.parse(lastMessage['created_at'] as String).toLocal(),
      unreadCount: (json['unread_count'] as num).toInt(),
    );
  }

  @override
  Future<List<Conversation>> getConversations() async {
    final data = await api.get('/chat/conversations') as List;
    return data
        .map((item) => parseConversation(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Conversation> getConversationDetails(String conversationID) async {
    return parseConversation(
      await api.get('/chat/conversations/$conversationID')
          as Map<String, dynamic>,
    );
  }

  @override
  Future<List<Message>> getMessages(
    String conversationID, {
    DateTime? before,
  }) async {
    final data =
        await api.get(
              '/chat/conversations/$conversationID/messages',
              query: {
                'limit': '100',
                'before': ?before?.toUtc().toIso8601String(),
              },
            )
            as List;
    return data
        .map((item) => parseMessage(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Message> sendMessage(String conversationID, String content) async {
    return parseMessage(
      await api.post('/chat/conversations/$conversationID/messages', {
            'content': content.trim(),
          })
          as Map<String, dynamic>,
    );
  }

  @override
  Future<List<PatientSearchResult>> searchPatients(String query) async {
    final data =
        await api.get('/chat/patients', query: {'q': query.trim()}) as List;
    return data
        .map(
          (item) => PatientSearchResult(
            userID: item['id'] as String,
            fullName: item['display_name'] as String,
          ),
        )
        .toList();
  }

  @override
  Future<Conversation> startNewConversation(
    String recipientUserID,
    String initialMessage,
  ) async {
    return parseConversation(
      await api.post('/chat/conversations', {
            'recipient_user_id': recipientUserID,
            'initial_message': initialMessage.trim(),
          })
          as Map<String, dynamic>,
    );
  }

  @override
  Future<void> markAsRead(String conversationID) async {
    await api.post('/chat/conversations/$conversationID/read');
  }

  @override
  Future<void> simulatePatientResponse(
    String conversationID,
    bool accept,
  ) async {
    throw UnimplementedError('Chỉ dùng cho mock data');
  }
}
