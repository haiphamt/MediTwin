import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../auth/auth_session.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';

class CommunityConfig {
  static const useApi = true;
  static String get baseUrl => apiBaseUrl;
}

final communityApiProvider = Provider<CommunityApi>((ref) {
  ref.watch(authProvider.select((state) => state.user?.userID));
  return CommunityApi(session: authSession);
});

class CommunityApiException implements Exception {
  final String message;
  final int? statusCode;
  const CommunityApiException(this.message, {this.statusCode});
  @override
  String toString() => message;
}

class CommunityApi {
  CommunityApi({
    http.Client? client,
    String? baseUrl,
    String? token,
    AuthSession? session,
  }) : session =
           session ??
           (AuthSession(client: client, baseUrl: baseUrl)..accessToken = token);
  final AuthSession session;
  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _request('GET', path, query: query);
  Future<dynamic> post(String path, [Map<String, dynamic>? body]) =>
      _request('POST', path, body: body);
  Future<dynamic> patch(String path, Map<String, dynamic> body) =>
      _request('PATCH', path, body: body);
  Future<dynamic> delete(String path) => _request('DELETE', path);
  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
  }) async {
    try {
      return await session.request(method, path, body: body, query: query);
    } on SessionException catch (error) {
      throw CommunityApiException(error.message, statusCode: error.statusCode);
    }
  }
}
