import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:meditwin/features/ai_assistant/data/repositories/chatbot_repository.dart';
import 'package:meditwin/features/ai_assistant/domain/models/chatbot_models.dart';

void main() {
  for (final baseUrl in [
    'https://chat.example/',
    'https://chat.example/api/v1',
    'https://chat.example/api/v1/',
  ]) {
    test('uses the root chat endpoint with base URL $baseUrl', () async {
      final repository = ChatbotRepository(
        baseUrl: baseUrl,
        client: MockClient((request) async {
          expect(request.url.toString(), 'https://chat.example/api/chat');
          return http.Response(jsonEncode({'reply': 'OK'}), 200);
        }),
      );

      expect(
        (await repository.send(
          const ChatbotRequest(message: 'Xin chào'),
        )).reply,
        'OK',
      );
    });
  }

  test('sends the current Firebase token with a chat request', () async {
    final repository = ChatbotRepository(
      baseUrl: 'https://chat.example/api/v1',
      tokenProvider: () async => 'qa-token',
      client: MockClient((request) async {
        expect(request.headers['Authorization'], 'Bearer qa-token');
        return http.Response(jsonEncode({'reply': 'OK'}), 200);
      }),
    );
    expect(
      (await repository.send(const ChatbotRequest(message: 'Xin chào'))).reply,
      'OK',
    );
  });

  test(
    'sends the chatbot API contract including image and prescription',
    () async {
      late Map<String, dynamic> sentPayload;
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.toString(), 'https://chat.example/api/chat');
        sentPayload = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'reply': 'Thuốc còn hạn.',
            'matched_drug': 'Panadol',
            'intent': 'expiry_lookup',
            'prescription_mode': true,
            'retrieval_status': 'partial',
            'database_status': 'ready',
            'sources': [
              {
                'id': 1,
                'kind': 'database',
                'title': 'Cục Quản lý Dược',
                'url': 'https://dav.gov.vn/thuoc',
                'page': 2,
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });
      final repository = ChatbotRepository(
        baseUrl: 'https://chat.example',
        client: client,
      );

      final response = await repository.send(
        ChatbotRequest(
          message: 'Kiểm tra thuốc này',
          imageBytes: Uint8List.fromList([1, 2, 3]),
          imageMimeType: 'image/png',
          prescriptionContext: const [
            ChatPrescriptionItem(
              drugName: 'Panadol',
              dosage: '500mg',
              diagnosis: 'Cảm cúm',
            ),
          ],
        ),
      );

      expect(sentPayload['message'], 'Kiểm tra thuốc này');
      expect(sentPayload['language'], 'vi');
      expect(sentPayload['image_data'], 'data:image/png;base64,AQID');
      expect(sentPayload['image_mime_type'], 'image/png');
      expect(
        (sentPayload['prescription_context'] as List).single,
        containsPair('drug_name', 'Panadol'),
      );
      expect(response.reply, 'Thuốc còn hạn.');
      expect(response.matchedDrug, 'Panadol');
      expect(response.intent, 'expiry_lookup');
      expect(response.prescriptionMode, isTrue);
      expect(response.retrievalStatus, 'partial');
      expect(response.databaseStatus, 'ready');
      expect(response.sources.single.url, 'https://dav.gov.vn/thuoc');
      expect(response.sources.single.page, 2);
    },
  );

  test('older backend response keeps compatible defaults', () {
    final response = ChatbotResponse.fromJson({
      'reply': 'Hello',
      'intent': 'ai_consult',
      'prescription_mode': false,
    });
    expect(response.sources, isEmpty);
    expect(response.drugChoices, isEmpty);
    expect(response.retrievalStatus, 'insufficient_evidence');
  });

  test('surfaces detail returned by a failed chatbot request', () async {
    final repository = ChatbotRepository(
      baseUrl: 'https://chat.example',
      client: MockClient(
        (_) async => http.Response.bytes(
          utf8.encode(jsonEncode({'detail': 'Tin nhắn không được để trống.'})),
          400,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      ),
    );

    expect(
      () => repository.send(const ChatbotRequest(message: '')),
      throwsA(
        isA<ChatbotException>().having(
          (error) => error.message,
          'message',
          'Tin nhắn không được để trống.',
        ),
      ),
    );
  });
}
