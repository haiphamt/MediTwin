import 'dart:async';
import '../../domain/entities/chat_entities.dart';
import '../../domain/repositories/chat_repository.dart';

class ChatRepositoryMockImpl implements ChatRepository {
  @override
  Future<void> markAsRead(String conversationID) async {
    final index = _conversations.indexWhere(
      (item) => item.conversationID == conversationID,
    );
    if (index != -1)
      _conversations[index] = _conversations[index].copyWith(unreadCount: 0);
  }

  final String currentUserID;

  // Mock singleton state so data persists during session
  static final List<Conversation> _conversations = [
    Conversation(
      conversationID: 'conv_1',
      initiatorUserID: 'doctor_1',
      recipientUserID: 'patient_1',
      status: 'active',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      respondedAt: DateTime.now().subtract(const Duration(days: 1)),
      partnerName: 'Nguyễn Văn Bệnh Nhân',
      lastMessageContent: 'Vâng, tôi sẽ uống thuốc đúng giờ. Cảm ơn bác sĩ.',
      lastMessageAt: DateTime.now().subtract(const Duration(hours: 1)),
      unreadCount: 0,
    ),
    Conversation(
      conversationID: 'conv_2',
      initiatorUserID: 'doctor_1',
      recipientUserID: 'patient_2',
      status: 'pending', // Doctor initiated, waiting
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      partnerName: 'Trần Thị Thu',
      lastMessageContent:
          'Chào bạn, tôi là BS Hữu Bình. Bạn có thể cho tôi xem lại sổ khám bệnh hôm qua không?',
      lastMessageAt: DateTime.now().subtract(const Duration(hours: 5)),
      unreadCount: 0,
    ),
    Conversation(
      conversationID: 'conv_3',
      initiatorUserID: 'patient_3', // Kênh 1: Từ Forum (bệnh nhân chủ động)
      recipientUserID: 'doctor_1',
      status: 'active',
      sourceType: 'forum',
      sourceRefID: 'post_123',
      createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      partnerName: 'Lê Hoàng Tâm',
      lastMessageContent: 'Bác sĩ cho em hỏi thêm về thuốc đang uống ạ.',
      lastMessageAt: DateTime.now().subtract(const Duration(minutes: 30)),
      unreadCount: 1,
    ),
  ];

  static final List<Message> _messages = [
    // Messages for conv_1
    Message(
      messageID: 'm1',
      conversationID: 'conv_1',
      senderUserID: 'doctor_1',
      content: 'Chào bạn, kết quả xét nghiệm của bạn bình thường nhé.',
      sentAt: DateTime.now().subtract(const Duration(days: 1)),
      isRead: true,
    ),
    Message(
      messageID: 'm2',
      conversationID: 'conv_1',
      senderUserID: 'patient_1',
      content: 'Vâng, tôi sẽ uống thuốc đúng giờ. Cảm ơn bác sĩ.',
      sentAt: DateTime.now().subtract(const Duration(hours: 1)),
      isRead: true,
    ),

    // Messages for conv_2
    Message(
      messageID: 'm3',
      conversationID: 'conv_2',
      senderUserID: 'doctor_1',
      content:
          'Chào bạn, tôi là BS Hữu Bình. Bạn có thể cho tôi xem lại sổ khám bệnh hôm qua không?',
      sentAt: DateTime.now().subtract(const Duration(hours: 5)),
      isRead: true,
    ),

    // Messages for conv_3
    Message(
      messageID: 'm4',
      conversationID: 'conv_3',
      senderUserID: 'patient_3',
      content: 'Bác sĩ cho em hỏi thêm về thuốc đang uống ạ.',
      sentAt: DateTime.now().subtract(const Duration(minutes: 30)),
      isRead: false,
    ),
  ];

  static final List<PatientSearchResult> _patients = [
    const PatientSearchResult(
      userID: 'patient_4',
      fullName: 'Đặng Mộng Mơ',
      phoneNumber: '0987654321',
    ),
    const PatientSearchResult(
      userID: 'patient_5',
      fullName: 'Hoàng Thùy Linh',
      phoneNumber: '0912345678',
    ),
    const PatientSearchResult(
      userID: 'patient_6',
      fullName: 'Vũ Đức Duy',
      phoneNumber: '0933333333',
    ),
  ];

  ChatRepositoryMockImpl({required this.currentUserID});

  @override
  Future<List<Conversation>> getConversations() async {
    await Future.delayed(const Duration(milliseconds: 500));
    // If testing "empty state", we could clear or return empty.
    // For now, return all since we want to show both active and pending.
    return List.from(_conversations);
  }

  @override
  Future<Conversation> getConversationDetails(String conversationID) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _conversations.firstWhere((c) => c.conversationID == conversationID);
  }

  @override
  Future<List<Message>> getMessages(
    String conversationID, {
    DateTime? before,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final msgs = _messages
        .where((m) => m.conversationID == conversationID)
        .toList();
    msgs.sort((a, b) => a.sentAt.compareTo(b.sentAt)); // oldest first
    return msgs;
  }

  @override
  Future<Message> sendMessage(String conversationID, String content) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final newMsg = Message(
      messageID: DateTime.now().millisecondsSinceEpoch.toString(),
      conversationID: conversationID,
      senderUserID: currentUserID,
      content: content,
      sentAt: DateTime.now(),
      isRead: false,
    );

    _messages.add(newMsg);

    // Update conversation last message
    final index = _conversations.indexWhere(
      (c) => c.conversationID == conversationID,
    );
    if (index != -1) {
      _conversations[index] = _conversations[index].copyWith(
        lastMessageContent: content,
        lastMessageAt: DateTime.now(),
      );
    }

    return newMsg;
  }

  @override
  Future<List<PatientSearchResult>> searchPatients(String query) async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (query.isEmpty) return [];
    return _patients
        .where(
          (p) =>
              p.fullName.toLowerCase().contains(query.toLowerCase()) ||
              (p.phoneNumber != null && p.phoneNumber!.contains(query)),
        )
        .toList();
  }

  @override
  Future<Conversation> startNewConversation(
    String recipientUserID,
    String initialMessage,
  ) async {
    await Future.delayed(const Duration(milliseconds: 800));

    // Check if already exists
    final existing = _conversations
        .where(
          (c) =>
              (c.initiatorUserID == currentUserID &&
                  c.recipientUserID == recipientUserID) ||
              (c.initiatorUserID == recipientUserID &&
                  c.recipientUserID == currentUserID),
        )
        .toList();

    if (existing.isNotEmpty) {
      return existing.first; // Should navigate to existing
    }

    final patient = _patients.firstWhere((p) => p.userID == recipientUserID);

    final convId = 'conv_${DateTime.now().millisecondsSinceEpoch}';
    final newConv = Conversation(
      conversationID: convId,
      initiatorUserID: currentUserID,
      recipientUserID: recipientUserID,
      status: 'pending',
      createdAt: DateTime.now(),
      partnerName: patient.fullName,
      partnerAvatar: patient.avatarURL,
      lastMessageContent: initialMessage,
      lastMessageAt: DateTime.now(),
    );

    _conversations.add(newConv);

    final newMsg = Message(
      messageID: DateTime.now().millisecondsSinceEpoch.toString(),
      conversationID: convId,
      senderUserID: currentUserID,
      content: initialMessage,
      sentAt: DateTime.now(),
      isRead: false,
    );
    _messages.add(newMsg);

    return newConv;
  }

  @override
  Future<void> simulatePatientResponse(
    String conversationID,
    bool accept,
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _conversations.indexWhere(
      (c) => c.conversationID == conversationID,
    );
    if (index != -1) {
      _conversations[index] = _conversations[index].copyWith(
        status: accept ? 'active' : 'rejected',
        respondedAt: DateTime.now(),
      );

      if (accept) {
        // Add a mock response message
        final mockMsg = Message(
          messageID: DateTime.now().millisecondsSinceEpoch.toString(),
          conversationID: conversationID,
          senderUserID: _conversations[index].recipientUserID, // the patient
          content: 'Dạ cháu chào bác sĩ ạ.',
          sentAt: DateTime.now(),
          isRead: false,
        );
        _messages.add(mockMsg);

        _conversations[index] = _conversations[index].copyWith(
          lastMessageContent: mockMsg.content,
          lastMessageAt: mockMsg.sentAt,
          unreadCount: 1,
        );
      }
    }
  }
}
