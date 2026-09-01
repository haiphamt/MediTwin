import '../../../../shared/enums/user_role.dart';
import '../../../../shared/enums/verification_status.dart';

class AuthUser {
  final String userID;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final String? avatarURL;
  final UserRole role;
  final VerificationStatus
  status; // This corresponds to DOCTOR_VERIFICATION.Status OR USER.Status based on logic. Wait, let's keep it as VerificationStatus for router logic.

  const AuthUser({
    required this.userID,
    required this.fullName,
    required this.email,
    this.phoneNumber,
    this.avatarURL,
    required this.role,
    this.status = VerificationStatus.none,
  });

  // Helper for router
  VerificationStatus get verificationStatus => status;
}
