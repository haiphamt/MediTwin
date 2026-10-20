import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../auth/auth_session.dart';
import '../../features/auth/domain/models/user_model.dart';

/// Bridges verified Firebase accounts and MediTwin accounts into one session.
class FirebaseSessionService {
  static UserModel? current;
  static String get apiUrl => '${authSession.baseUrl}/api/v1';
  static UserModel _account(Map<String, dynamic> data) => UserModel(
    id: data['userID'] as String,
    fullName: data['fullName'] as String,
    avatarUrl: '',
    email: data['email'] as String,
    profileId: data['profileID'] as String,
  );

  static Future<String?> accessToken() async {
    if (!authSession.isLoggedIn && current != null) {
      try {
        await refresh();
      } catch (_) {
        return null;
      }
    }
    return authSession.validAccessToken();
  }

  static Future<UserModel?> restore() async {
    final revision = authSession.revision;
    if (authSession.isLoggedIn) return current;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || !user.emailVerified) {
      current = null;
      return null;
    }
    try {
      return await refresh(expectedRevision: revision);
    } catch (error) {
      if (authSession.revision != revision) return current;
      if (error is SessionException && {401, 403}.contains(error.statusCode)) {
        current = null;
        await authSession.logout();
        return null;
      }
      // Only a still-authenticated SDK account can unlock cached offline data.
      final saved = (await SharedPreferences.getInstance()).getString(
        'authenticated-account',
      );
      if (saved == null) rethrow;
      final data = jsonDecode(saved) as Map<String, dynamic>;
      if (data['firebaseUid'] != user.uid || data['apiUrl'] != apiUrl) rethrow;
      current = _account(data);
      return current;
    }
  }

  static Future<UserModel> refresh({int? expectedRevision}) async {
    final revision = expectedRevision ?? authSession.revision;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || !user.emailVerified) {
      throw StateError('Vui lòng xác minh email trước khi đăng nhập');
    }
    final token = await user.getIdToken().timeout(const Duration(seconds: 10));
    final response = await http
        .post(
          Uri.parse('$apiUrl/auth/firebase-session'),
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw SessionException(
        'Không mở được phiên tài khoản (${response.statusCode})',
        statusCode: response.statusCode,
      );
    }
    final data =
        (jsonDecode(response.body) as Map<String, dynamic>)['data']
            as Map<String, dynamic>;
    if (authSession.revision != revision ||
        FirebaseAuth.instance.currentUser?.uid != user.uid) {
      // A late restore must not replace a newer login or logout.
      try {
        await authSession.request(
          'POST',
          '/auth/logout',
          authenticated: false,
          body: {'refresh_token': data['refresh_token']},
        );
      } catch (_) {}
      throw StateError('Account changed while restoring the session');
    }
    await authSession.acceptExternalSession(data);
    current = _account(data);
    authSession.attachProfile(current!.profileId!);
    // JWT access/refresh tokens remain in memory only.
    final cached = {
      'userID': current!.id,
      'profileID': current!.profileId,
      'fullName': current!.fullName,
      'email': current!.email,
      'firebaseUid': user.uid,
      'apiUrl': apiUrl,
    };
    await (await SharedPreferences.getInstance()).setString(
      'authenticated-account',
      jsonEncode(cached),
    );
    return current!;
  }

  static Future<UserModel> attachBackendSession() async {
    final data = Map<String, dynamic>.from(
      await authSession.request('POST', '/auth/mobile-profile') as Map,
    );
    current = _account(data);
    authSession.attachProfile(current!.profileId!);
    return current!;
  }

  static Future<UserModel> signIn(
    String email,
    String password, {
    bool firebase = false,
  }) async {
    if (firebase) {
      final credentials = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email.trim(), password: password);
      await credentials.user?.reload();
      return refresh();
    }
    await authSession.login(email, password, role: 'patient');
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
    await (await SharedPreferences.getInstance()).remove(
      'authenticated-account',
    );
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
    String password, {
    bool firebase = false,
  }) async {
    if (firebase) {
      final result = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await result.user?.updateDisplayName(name.trim());
      await result.user?.sendEmailVerification();
      await FirebaseAuth.instance.signOut();
      return;
    }
    await authSession.register(name, email, password, role: 'patient');
    await authSession.logout();
  }

  static Future<void> clear() async {
    current = null;
    await authSession.logout();
    await (await SharedPreferences.getInstance()).remove(
      'authenticated-account',
    );
  }
}
