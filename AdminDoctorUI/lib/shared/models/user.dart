import '../enums/user_role.dart';
import '../enums/verification_status.dart';

class User {
  final String id;
  final String email;
  final String name;
  final UserRole role;
  final VerificationStatus verificationStatus;
  final bool isActive;

  const User({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.verificationStatus = VerificationStatus.none,
    this.isActive = true,
  });
}
