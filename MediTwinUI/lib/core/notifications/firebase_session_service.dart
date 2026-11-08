import '../auth/auth_session.dart';
import '../../features/auth/domain/models/user_model.dart';

/// Legacy class name retained for callers; all accounts use MediTwin sessions.
class FirebaseSessionService {
  static UserModel? current;
  static String get apiUrl => '${authSession.baseUrl}/api/v1';

  static Future<String?> accessToken() => authSession.validAccessToken();

  static Future<UserModel?> restore() async {
    // Tokens are memory-only. Cached preferences cannot unlock a session.
    if (!authSession.isLoggedIn) {
      current = null;
      return null;
    }
    return current ?? await attachBackendSession();
  }

  static Future<UserModel> refresh({int? expectedRevision}) async {
    if (!await authSession.refresh()) {
      throw StateError('Vui lòng đăng nhập lại');
    }
    return attachBackendSession();
  }

  static Future<UserModel> attachBackendSession() async {
    final revision = authSession.revision;
    final userId = authSession.user?['id'];
    final data = Map<String, dynamic>.from(
      await authSession.request('POST', '/auth/mobile-profile') as Map,
    );
    if (revision != authSession.revision || userId != authSession.user?['id']) {
      throw StateError('Account changed while opening the profile');
    }
    current = UserModel(
      id: data['userID'] as String,
      fullName: data['fullName'] as String,
      avatarUrl: '',
      email: data['email'] as String,
      profileId: data['profileID'] as String,
    );
    authSession.attachProfile(current!.profileId!);
    return current!;
  }

  static Future<UserModel> signIn(String email, String password) async {
    current = null;
    await authSession.login(email, password, role: 'patient');
    try {
      return await attachBackendSession();
    } catch (_) {
      await authSession.logout();
      rethrow;
    }
  }

  static Future<void> register(
    String name,
    String email,
    String password,
  ) async {
    await authSession.register(name, email, password, role: 'patient');
    await authSession.logout();
  }

  static Future<void> clear() async {
    current = null;
    await authSession.logout();
  }
}
