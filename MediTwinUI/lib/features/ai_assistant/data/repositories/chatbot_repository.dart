import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../../../../core/auth/auth_session.dart';

import '../../domain/models/chatbot_models.dart';

class ChatbotException implements Exception {
  final String message;

  const ChatbotException(this.message);

  @override
  String toString() => message;
}

class ChatbotRepository {
  ChatbotRepository({
    required String baseUrl,
    http.Client? client,
    this.tokenProvider,
  }) : baseUrl = baseUrl
           .replaceAll(RegExp(r'/+$'), '')
           .replaceFirst(RegExp(r'/api/v1$'), ''),
       _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;
  final Future<String?> Function()? tokenProvider;

  Future<ChatbotResponse> send(ChatbotRequest request) async {
    final payload = <String, dynamic>{
      'message': request.message,
      'language': request.language,
      'revoke_prescription_access': request.revokePrescriptionAccess,
      if (request.prescriptionContext != null)
        'prescription_context': request.prescriptionContext!
            .map((item) => item.toJson())
            .toList(),
      if (request.imageBytes != null)
        'image_data':
            'data:${request.imageMimeType ?? 'image/jpeg'};base64,${base64Encode(request.imageBytes!)}',
      if (request.imageBytes != null)
        'image_mime_type': request.imageMimeType ?? 'image/jpeg',
    };

    try {
      final token = await tokenProvider?.call();
      final response = await _client
          .post(
            Uri.parse('$baseUrl/api/chat'),
            headers: {
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 70));

      final decodedBody = utf8.decode(response.bodyBytes);
      final decoded = decodedBody.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(decodedBody) as Map<String, dynamic>;

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ChatbotException(
          decoded['detail'] as String? ??
              'Máy chủ chatbot trả về lỗi ${response.statusCode}.',
        );
      }

      return ChatbotResponse.fromJson(decoded);
    } on ChatbotException {
      rethrow;
    } on FormatException {
      throw const ChatbotException('Phản hồi từ chatbot không đúng định dạng.');
    } catch (_) {
      throw const ChatbotException(
        'Không thể kết nối tới chatbot. Hãy kiểm tra máy chủ và thử lại.',
      );
    }
  }
}

String get _defaultChatbotBaseUrl {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8000';
  }
  return 'http://localhost:8000';
}

final chatbotBaseUrlProvider = Provider<String>((ref) {
  const configuredUrl = String.fromEnvironment(
    'MEDITWIN_API_URL',
    defaultValue: String.fromEnvironment('CHATBOT_API_URL'),
  );
  final url = configuredUrl.isEmpty ? _defaultChatbotBaseUrl : configuredUrl;
  return url.replaceAll(RegExp(r'/+$'), '');
});

final chatbotRepositoryProvider = Provider<ChatbotRepository>((ref) {
  return ChatbotRepository(
    baseUrl: ref.watch(chatbotBaseUrlProvider),
    tokenProvider: () => authSession.validAccessToken(),
  );
});
