import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

final adminApiProvider = ChangeNotifierProvider<AdminApi>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return AdminApi(client: client);
});

class AdminApiException implements Exception {
  final String message;
  final int? statusCode;
  const AdminApiException(this.message, {this.statusCode});
  @override
  String toString() => message;
}

/// Session tokens stay in memory; a reload requires signing in again.
class AdminApi extends ChangeNotifier {
  final http.Client client;
  final String baseUrl;
  String? _accessToken;
  String? _refreshToken;
  Future<bool>? _refreshing;
  Map<String, dynamic>? user;

  AdminApi({required this.client, String? baseUrl})
    : baseUrl =
          baseUrl ??
          const String.fromEnvironment(
            'MEDITWIN_API_URL',
            defaultValue: 'http://localhost:8000',
          );

  bool get isAuthenticated => _accessToken != null && user?['role'] == 'admin';

  Future<void> login(String email, String password) async {
    final data = await _send(
      'POST',
      '/auth/login',
      body: {'email': email.trim(), 'password': password, 'platform': 'web'},
    );
    _setSession(Map<String, dynamic>.from(data as Map));
    if (user?['role'] != 'admin') {
      await logout();
      throw const AdminApiException('Tài khoản này không có quyền quản trị.');
    }
    notifyListeners();
  }

  void _setSession(Map<String, dynamic> data) {
    _accessToken = data['access_token'] as String;
    _refreshToken = data['refresh_token'] as String;
    user = Map<String, dynamic>.from(data['user'] as Map);
  }

  Future<void> logout() async {
    final token = _refreshToken;
    _accessToken = null;
    _refreshToken = null;
    user = null;
    notifyListeners();
    if (token != null) {
      try {
        await _send('POST', '/auth/logout', body: {'refresh_token': token});
      } on AdminApiException {
        // Local session is already cleared if the server is unavailable.
      }
    }
  }

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      request('GET', path, query: query);
  Future<dynamic> post(String path, Map<String, dynamic> body) =>
      request('POST', path, body: body);
  Future<dynamic> patch(String path, Map<String, dynamic> body) =>
      request('PATCH', path, body: body);
  Future<dynamic> delete(String path) => request('DELETE', path);
  Future<Uint8List> getBytes(String path) async =>
      await request('GET', path, binary: true) as Uint8List;

  Future<dynamic> request(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
    bool binary = false,
  }) async {
    if (!isAuthenticated) {
      throw const AdminApiException(
        'Vui lòng đăng nhập tài khoản quản trị.',
        statusCode: 401,
      );
    }
    final previousToken = _accessToken;
    try {
      return await _send(
        method,
        path,
        query: query,
        body: body,
        token: previousToken,
        binary: binary,
      );
    } on AdminApiException catch (error) {
      if (error.statusCode != 401) rethrow;
      // Concurrent requests share refresh, and late 401s use the fresh token.
      final refreshed =
          previousToken != _accessToken && isAuthenticated ||
          await (_refreshing ??= _refresh().whenComplete(
            () => _refreshing = null,
          ));
      if (!refreshed) rethrow;
      try {
        return await _send(
          method,
          path,
          query: query,
          body: body,
          token: _accessToken,
          binary: binary,
        );
      } on AdminApiException catch (retryError) {
        if (retryError.statusCode == 401) _clearSession();
        rethrow;
      }
    }
  }

  Future<bool> _refresh() async {
    final token = _refreshToken;
    if (token == null) return false;
    try {
      final data = await _send(
        'POST',
        '/auth/refresh',
        body: {'refresh_token': token},
      );
      if (_refreshToken != token) return false;
      _setSession(Map<String, dynamic>.from(data as Map));
      if (user?['role'] != 'admin') {
        _clearSession();
        return false;
      }
      notifyListeners();
      return true;
    } on AdminApiException catch (error) {
      if (error.statusCode == 401 || error.statusCode == 403) _clearSession();
      rethrow;
    }
  }

  void _clearSession() {
    _accessToken = null;
    _refreshToken = null;
    user = null;
    notifyListeners();
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
    String? token,
    bool binary = false,
  }) async {
    final root = baseUrl.replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.parse('$root/api/v1$path').replace(queryParameters: query);
    final request = http.Request(method, uri)
      ..headers['Content-Type'] = 'application/json; charset=utf-8';
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) request.body = jsonEncode(body);
    try {
      final response = await http.Response.fromStream(
        await client.send(request).timeout(const Duration(seconds: 20)),
      ).timeout(const Duration(seconds: 20));
      if (binary && response.statusCode >= 200 && response.statusCode < 300) {
        return response.bodyBytes;
      }
      dynamic result;
      try {
        result = response.bodyBytes.isEmpty
            ? null
            : jsonDecode(utf8.decode(response.bodyBytes));
      } on FormatException {
        throw const AdminApiException(
          'Máy chủ trả về dữ liệu không hợp lệ. Vui lòng thử lại.',
        );
      }
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return result is Map ? result['data'] : result;
      }
      final detail = result is Map
          ? result['detail'] ?? result['message'] ?? result['error']
          : null;
      throw AdminApiException(
        detail is String
            ? detail
            : detail is Map && detail['message'] is String
            ? detail['message'] as String
            : switch (response.statusCode) {
                401 => 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
                403 => 'Tài khoản không có quyền thực hiện thao tác này.',
                404 => 'Nội dung không còn tồn tại. Hãy tải lại danh sách.',
                409 =>
                  'Dữ liệu vừa thay đổi hoặc đã tồn tại. Hãy tải lại danh sách.',
                422 => 'Thông tin chưa hợp lệ. Kiểm tra các trường và gửi lại.',
                429 => 'Bạn thao tác quá nhanh. Vui lòng chờ rồi thử lại.',
                _ => 'Không thể hoàn tất thao tác. Vui lòng thử lại.',
              },
        statusCode: response.statusCode,
      );
    } on TimeoutException {
      throw const AdminApiException(
        'Kết nối quá thời gian chờ. Vui lòng thử lại.',
      );
    } on http.ClientException {
      throw const AdminApiException(
        'Không kết nối được máy chủ. Kiểm tra mạng và thử lại.',
      );
    }
  }
}
