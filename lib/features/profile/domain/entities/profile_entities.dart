import '../../../../shared/enums/verification_status.dart';

class DoctorProfile {
  final String userID;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String? avatarURL;
  final String licenseNumber;
  final String specialty;
  final String workplace;
  final String? evidenceFileURL;
  final VerificationStatus status;

  const DoctorProfile({
    required this.userID,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    this.avatarURL,
    required this.licenseNumber,
    required this.specialty,
    required this.workplace,
    this.evidenceFileURL,
    required this.status,
  });

  DoctorProfile copyWith({
    String? fullName,
    String? email,
    String? phoneNumber,
    String? avatarURL,
    String? licenseNumber,
    String? specialty,
    String? workplace,
    String? evidenceFileURL,
    VerificationStatus? status,
  }) {
    return DoctorProfile(
      userID: userID,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      avatarURL: avatarURL ?? this.avatarURL,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      specialty: specialty ?? this.specialty,
      workplace: workplace ?? this.workplace,
      evidenceFileURL: evidenceFileURL ?? this.evidenceFileURL,
      status: status ?? this.status,
    );
  }
}

class NotificationSettings {
  final bool newMessages;
  final bool newForumQuestions;
  final bool chatInvitations;
  final bool verificationUpdates;

  const NotificationSettings({
    this.newMessages = true,
    this.newForumQuestions = true,
    this.chatInvitations = true,
    this.verificationUpdates = true,
  });

  NotificationSettings copyWith({
    bool? newMessages,
    bool? newForumQuestions,
    bool? chatInvitations,
    bool? verificationUpdates,
  }) {
    return NotificationSettings(
      newMessages: newMessages ?? this.newMessages,
      newForumQuestions: newForumQuestions ?? this.newForumQuestions,
      chatInvitations: chatInvitations ?? this.chatInvitations,
      verificationUpdates: verificationUpdates ?? this.verificationUpdates,
    );
  }
}
