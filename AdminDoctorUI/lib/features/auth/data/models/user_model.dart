import '../../../../shared/enums/user_role.dart';
import '../../../../shared/enums/verification_status.dart';
import '../../domain/entities/user.dart' as auth;

class UserModel {
  final String userID;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final String? avatarURL;
  final String role;
  final String status;

  UserModel({
    required this.userID,
    required this.fullName,
    required this.email,
    this.phoneNumber,
    this.avatarURL,
    required this.role,
    required this.status,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    userID: json['UserID'] ?? json['id'] ?? '',
    fullName: json['FullName'] ?? json['name'] ?? '',
    email: json['Email'] ?? json['email'] ?? '',
    phoneNumber: json['PhoneNumber'],
    avatarURL: json['AvatarURL'],
    role: json['Role'] ?? json['role'] ?? 'patient',
    status: json['Status'] ?? json['verification_status'] ?? 'none',
  );

  auth.AuthUser toEntity() => auth.AuthUser(
    userID: userID,
    fullName: fullName,
    email: email,
    phoneNumber: phoneNumber,
    avatarURL: avatarURL,
    role: role == 'doctor'
        ? UserRole.doctor
        : role == 'admin'
        ? UserRole.admin
        : UserRole.patient,
    status: _parseStatus(status),
  );

  static VerificationStatus _parseStatus(String s) {
    switch (s.toLowerCase()) {
      case 'pending':
        return VerificationStatus.pending;
      case 'approved':
      case 'verified':
        return VerificationStatus.approved;
      case 'rejected':
        return VerificationStatus.rejected;
      default:
        return VerificationStatus.none;
    }
  }
}
