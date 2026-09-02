import '../entities/user.dart';

/// Auth Repository interface (domain layer)
abstract class AuthRepository {
  Future<AuthUser> login(String email, String password);
  Future<AuthUser> register(
    String fullName,
    String email,
    String phoneNumber,
    String password,
    String role,
  );
  Future<void> logout();
}
