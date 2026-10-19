import 'package:intl/intl.dart';

DateTime communityDate(dynamic value) =>
    DateTime.parse(value as String).toLocal();
String communityTime(DateTime value) =>
    DateFormat('dd/MM/yyyy HH:mm').format(value);

class CommunityTopic {
  const CommunityTopic({required this.id, required this.name});
  final String id;
  final String name;
  factory CommunityTopic.fromJson(Map<String, dynamic> json) =>
      CommunityTopic(id: json['id'] as String, name: json['name'] as String);
}

class CommunityAttachment {
  const CommunityAttachment({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
  });
  final String id;
  final String type;
  final String title;
  final String subtitle;
  factory CommunityAttachment.fromJson(Map<String, dynamic> json) =>
      CommunityAttachment(
        id: json['id'] as String,
        type: json['type'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String? ?? '',
      );
}

class CommunityComment {
  const CommunityComment({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.content,
    required this.createdAt,
    this.isVerifiedDoctor = false,
  });
  final String id;
  final String authorId;
  final String authorName;
  final String content;
  final DateTime createdAt;
  final bool isVerifiedDoctor;
  String get time => communityTime(createdAt);
  factory CommunityComment.fromJson(Map<String, dynamic> json) {
    final author = json['author'] as Map<String, dynamic>;
    return CommunityComment(
      id: json['id'] as String,
      authorId: author['id'] as String,
      authorName: author['display_name'] as String,
      content: json['content'] as String,
      createdAt: communityDate(json['created_at']),
      isVerifiedDoctor: author['is_verified_doctor'] == true,
    );
  }
}

class CommunityDoctor {
  const CommunityDoctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.hospital,
    this.isVerified = false,
  });
  final String id;
  final String name;
  final String specialty;
  final String hospital;
  final bool isVerified;
  factory CommunityDoctor.fromJson(Map<String, dynamic> json) =>
      CommunityDoctor(
        id: json['id'] as String,
        name: json['display_name'] as String,
        specialty: json['specialty'] as String? ?? '',
        hospital: json['hospital_name'] as String? ?? '',
        isVerified: json['is_verified_doctor'] == true,
      );
}

class CommunityMessage {
  const CommunityMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.content,
    required this.createdAt,
    this.attachmentType,
    this.attachmentId,
    this.attachmentSnapshot,
    this.isRead = false,
  });
  final String id;
  final String senderId;
  final String senderName;
  final String content;
  final DateTime createdAt;
  final String? attachmentType;
  final String? attachmentId;
  final Map<String, dynamic>? attachmentSnapshot;
  final bool isRead;
  factory CommunityMessage.fromJson(Map<String, dynamic> json) =>
      CommunityMessage(
        id: json['id'] as String,
        senderId: json['sender_user_id'] as String,
        senderName:
            (json['sender'] as Map<String, dynamic>)['display_name'] as String,
        content: json['content'] as String? ?? '',
        createdAt: communityDate(json['created_at']),
        attachmentType: json['attachment_type'] as String?,
        attachmentId: json['attachment_id'] as String?,
        attachmentSnapshot: json['attachment'] as Map<String, dynamic>?,
        isRead: json['read_at'] != null,
      );
}

class CommunityConversation {
  const CommunityConversation({
    required this.id,
    required this.doctorId,
    required this.doctorName,
    required this.doctorSpecialty,
    required this.status,
    required this.requestedByDoctor,
    this.lastMessage = '',
    this.lastMessageAt,
    this.unreadCount = 0,
  });
  final String id;
  final String doctorId;
  final String doctorName;
  final String doctorSpecialty;
  final String status;
  final bool requestedByDoctor;
  final String lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCount;
  bool get canSend => status == 'active';
  factory CommunityConversation.fromJson(Map<String, dynamic> json) {
    final participant = json['participant'] as Map<String, dynamic>;
    final last = json['last_message'] as Map<String, dynamic>?;
    return CommunityConversation(
      id: json['id'] as String,
      doctorId: json['doctor_user_id'] as String,
      doctorName: participant['display_name'] as String,
      doctorSpecialty: participant['specialty'] as String? ?? '',
      status: json['status'] as String,
      requestedByDoctor: json['initiated_by_user_id'] == json['doctor_user_id'],
      lastMessage: last?['content'] as String? ?? '',
      lastMessageAt: last == null ? null : communityDate(last['created_at']),
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
    );
  }
}
