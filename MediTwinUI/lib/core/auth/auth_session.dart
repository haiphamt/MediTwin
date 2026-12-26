import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

String get apiBaseUrl {
  const configured = String.fromEnvironment('MEDITWIN_API_URL');
  if (configured.isNotEmpty) {
    return configured
        .replaceAll(RegExp(r'/+$'), '')
        .replaceFirst(RegExp(r'/api/v1$'), '');
  }
  return !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:8000'
      : 'http://localhost:8000';
}

class SessionException implements Exception {
  const SessionException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}

/// Tokens live only in memory. Closing/reloading the app requires sign-in again.
/// Neither passwords nor long-lived tokens are written to browser storage.
class AuthSession extends ChangeNotifier {
  AuthSession({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      baseUrl = (baseUrl ?? apiBaseUrl)
          .replaceAll(RegExp(r'/+$'), '')
          .replaceFirst(RegExp(r'/api/v1$'), '');
  final http.Client _client;
  final String baseUrl;
  Map<String, dynamic>? user;
  String? accessToken;
  String? _refreshToken;
  Future<bool>? _refreshing;
  int _generation = 0;
  int get revision => _generation;
  bool get isLoggedIn => user != null && accessToken != null;

  Future<void> login(String email, String password, {String? role}) async {
    final generation = ++_generation;
    final data = await request(
      'POST',
      '/auth/login',
      authenticated: false,
      body: {
        'email': email.trim(),
        'password': password,
        'platform': kIsWeb
            ? 'web'
            : defaultTargetPlatform == TargetPlatform.iOS
            ? 'ios'
            : 'android',
      },
    );
    await _accept(data as Map<String, dynamic>, role, generation);
  }

  Future<void> register(
    String name,
    String email,
    String password, {
    required String role,
  }) async {
    final generation = ++_generation;
    final data = await request(
      'POST',
      '/auth/register',
      authenticated: false,
      body: {
        'display_name': name.trim(),
        'email': email.trim(),
        'password': password,
        'role': role,
        'platform': kIsWeb
            ? 'web'
            : defaultTargetPlatform == TargetPlatform.iOS
            ? 'ios'
            : 'android',
      },
    );
    await _accept(data as Map<String, dynamic>, role, generation);
  }

  Future<void> _accept(
    Map<String, dynamic> data,
    String? role,
    int generation,
  ) async {
    if (generation != _generation) return;
    final next = Map<String, dynamic>.from(data['user'] as Map);
    if (role != null && next['role'] != role) {
      await request(
        'POST',
        '/auth/logout',
        authenticated: false,
        body: {'refresh_token': data['refresh_token']},
      );
      throw SessionException(
        role == 'doctor'
            ? 'Vui lòng dùng tài khoản bác sĩ.'
            : 'Vui lòng dùng tài khoản bệnh nhân.',
      );
    }
    if (user?['id'] == next['id'] && user?['profile_id'] != null) {
      next['profile_id'] = user!['profile_id'];
    }
    user = next;
    accessToken = data['access_token'] as String;
    _refreshToken = data['refresh_token'] as String;
    notifyListeners();
  }

  void attachProfile(String profileId) {
    if (user == null) return;
    user!['profile_id'] = profileId;
    notifyListeners();
  }

  Future<void> acceptExternalSession(Map<String, dynamic> data) =>
      _accept(data, 'patient', ++_generation);

  Future<String?> validAccessToken() async {
    final token = accessToken;
    if (token == null) return null;
    try {
      final claims =
          jsonDecode(
                utf8.decode(
                  base64Url.decode(base64Url.normalize(token.split('.')[1])),
                ),
              )
              as Map;
      if ((claims['exp'] as num) * 1000 <=
          DateTime.now().millisecondsSinceEpoch + 30000) {
        if (!await refresh()) return null;
      }
    } catch (_) {
      // Test/custom transports may supply opaque tokens; the server validates them.
    }
    return accessToken;
  }

  Future<void> reloadUser() async {
    final generation = _generation;
    final data = await request('GET', '/auth/me');
    if (generation != _generation) return;
    user = Map<String, dynamic>.from(data as Map);
    notifyListeners();
  }

  Future<bool> refresh() =>
      _refreshing ??= _refresh().whenComplete(() => _refreshing = null);
  Future<bool> _refresh() async {
    final token = _refreshToken;
    final generation = _generation;
    if (token == null) return false;
    try {
      final data = await request(
        'POST',
        '/auth/refresh',
        authenticated: false,
        body: {'refresh_token': token},
      );
      if (generation != _generation) return false;
      await _accept(data as Map<String, dynamic>, null, generation);
      return true;
    } catch (_) {
      if (generation == _generation) clear();
      return false;
    }
  }

  void clear() {
    ++_generation;
    user = null;
    accessToken = null;
    _refreshToken = null;
    notifyListeners();
  }

  Future<void> logout() async {
    final token = _refreshToken;
    clear();
    if (token != null) {
      try {
        await request(
          'POST',
          '/auth/logout',
          authenticated: false,
          body: {'refresh_token': token},
        );
      } catch (_) {
        /* Local session already cleared. */
      }
    }
  }

  Future<dynamic> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
    bool authenticated = true,
    bool retry = true,
  }) async {
    final generation = _generation;
    if (authenticated && accessToken == null) {
      throw const SessionException(
        'Vui lòng đăng nhập để tiếp tục.',
        statusCode: 401,
      );
    }
    try {
      final req = http.Request(
        method,
        Uri.parse('$baseUrl/api/v1$path').replace(queryParameters: query),
      );
      req.headers['Content-Type'] = 'application/json; charset=utf-8';
      final sentToken = accessToken;
      if (authenticated) req.headers['Authorization'] = 'Bearer $sentToken';
      if (body != null) req.body = jsonEncode(body);
      final response = await http.Response.fromStream(
        await _client.send(req).timeout(const Duration(seconds: 20)),
      ).timeout(const Duration(seconds: 20));
      if (authenticated && generation != _generation) {
        throw const SessionException(
          'Phiên đăng nhập đã thay đổi.',
          statusCode: 401,
        );
      }
      final data = response.bodyBytes.isEmpty
          ? null
          : jsonDecode(utf8.decode(response.bodyBytes));
      if (response.statusCode == 401 && authenticated) {
        if (retry && (sentToken != accessToken || await refresh())) {
          if (generation != _generation) {
            throw const SessionException(
              'Phiên đăng nhập đã thay đổi.',
              statusCode: 401,
            );
          }
          return await request(
            method,
            path,
            body: body,
            query: query,
            retry: false,
          );
        }
        if (generation == _generation) clear();
      }
      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          (data is Map && data['success'] == false)) {
        final detail = data is Map
            ? data['detail'] ?? data['message'] ?? data['error']
            : null;
        final message = detail is String
            ? detail
            : detail is Map && detail['message'] is String
            ? detail['message'] as String
            : response.statusCode == 401
            ? 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.'
            : response.statusCode == 422
            ? 'Thông tin chưa hợp lệ. Vui lòng kiểm tra và gửi lại.'
            : 'Không thể hoàn tất thao tác. Vui lòng thử lại.';
        throw SessionException(message, statusCode: response.statusCode);
      }
      return data is Map && data.containsKey('success') ? data['data'] : data;
    } on SessionException {
      rethrow;
    } on FormatException {
      throw const SessionException('Máy chủ trả về dữ liệu không hợp lệ.');
    } on TimeoutException {
      throw const SessionException(
        'Kết nối quá thời gian chờ. Vui lòng thử lại.',
      );
    } on http.ClientException {
      throw const SessionException(
        'Không thể kết nối máy chủ. Kiểm tra kết nối mạng và thử lại.',
      );
    }
  }

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }
}

final authSession = AuthSession();
