import '../../../../core/auth/auth_session.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../presentation/providers/auth_provider.dart';

class AuthRepositoryImpl implements AuthRepository {
  @override
  Future<AuthUser> login(String email, String password) async {
    await authSession.login(email, password, role: 'doctor');
    return parseSessionUser(authSession.user!);
  }

  @override
  Future<AuthUser> register(
    String fullName,
    String email,
    String phoneNumber,
    String password,
    String role,
  ) async {
    await authSession.register(fullName, email, password, role: 'doctor');
    return parseSessionUser(authSession.user!);
  }

  @override
  Future<void> logout() => authSession.logout();
}
