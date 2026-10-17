class Conversation {
  final String conversationID;
  final String initiatorUserID;
  final String recipientUserID;
  final String status; // 'active', 'pending', 'rejected'
  final String? sourceType; // 'forum', 'direct'
  final String? sourceRefID;
  final DateTime createdAt;
  final DateTime? respondedAt;

  // Extra fields for UI mapping
  final String partnerName;
  final String? partnerAvatar;
  final String? lastMessageContent;
  final DateTime? lastMessageAt;
  final int unreadCount;

  const Conversation({
    required this.conversationID,
    required this.initiatorUserID,
    required this.recipientUserID,
    required this.status,
    this.sourceType,
    this.sourceRefID,
    required this.createdAt,
    this.respondedAt,
    required this.partnerName,
    this.partnerAvatar,
    this.lastMessageContent,
    this.lastMessageAt,
    this.unreadCount = 0,
  });

  Conversation copyWith({
    String? status,
    DateTime? respondedAt,
    String? lastMessageContent,
    DateTime? lastMessageAt,
    int? unreadCount,
  }) {
    return Conversation(
      conversationID: conversationID,
      initiatorUserID: initiatorUserID,
      recipientUserID: recipientUserID,
      status: status ?? this.status,
      sourceType: sourceType,
      sourceRefID: sourceRefID,
      createdAt: createdAt,
      respondedAt: respondedAt ?? this.respondedAt,
      partnerName: partnerName,
      partnerAvatar: partnerAvatar,
      lastMessageContent: lastMessageContent ?? this.lastMessageContent,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}

class Message {
  final String messageID;
  final String conversationID;
  final String senderUserID;
  final String content;
  final DateTime sentAt;
  final bool isRead;
  final String? attachmentType;
  final Map<String, dynamic>? attachment;

  const Message({
    required this.messageID,
    required this.conversationID,
    required this.senderUserID,
    required this.content,
    required this.sentAt,
    required this.isRead,
    this.attachmentType,
    this.attachment,
  });
}

class PatientSearchResult {
  final String userID;
  final String fullName;
  final String? avatarURL;
  final String? phoneNumber;

  const PatientSearchResult({
    required this.userID,
    required this.fullName,
    this.avatarURL,
    this.phoneNumber,
  });
}
