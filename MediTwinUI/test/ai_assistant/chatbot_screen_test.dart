import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:meditwin/features/ai_assistant/data/repositories/chatbot_repository.dart';
import 'package:meditwin/features/ai_assistant/domain/models/chatbot_models.dart';
import 'package:meditwin/features/ai_assistant/presentation/providers/ai_chat_provider.dart';
import 'package:meditwin/features/ai_assistant/presentation/screens/ai_assistant_screen.dart';
import 'package:meditwin/features/ai_assistant/presentation/widgets/chat_evidence.dart';

const speechChannel = MethodChannel('plugin.csdcorp.com/speech_to_text');
final microphoneButton = find.widgetWithIcon(
  IconButton,
  Icons.mic_none_rounded,
);
final activeMicrophoneButton = find.widgetWithIcon(
  IconButton,
  Icons.mic_rounded,
);

Future<void> speechEvent(
  WidgetTester tester,
  String method,
  Object value,
) async {
  tester.binding.channelBuffers.push(
    speechChannel.name,
    const StandardMethodCodec().encodeMethodCall(MethodCall(method, value)),
    (_) {},
  );
  await tester.pump();
}

String transcript(String words, {bool finalResult = false}) => jsonEncode({
  'alternates': [
    {'recognizedWords': words, 'confidence': 0.9},
  ],
  'resultType': finalResult ? 2 : 0,
});

Widget app(Widget child) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: const [Locale('vi'), Locale('en')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  home: child,
);

Future<void> showScreen(
  WidgetTester tester,
  ProviderContainer container,
) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: app(const AiAssistantScreen()),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.close_rounded).first);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async => initializeDateFormatting('vi_VN', null));
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(speechChannel, null);
  });

  testWidgets(
    'retry sends original image and current revoked consent through real repository',
    (tester) async {
      final sent = <Map<String, dynamic>>[];
      final repository = ChatbotRepository(
        baseUrl: 'https://chat.test',
        client: MockClient((request) async {
          sent.add(jsonDecode(request.body) as Map<String, dynamic>);
          return http.Response(
            jsonEncode({
              'reply': 'Thông tin có bằng chứng. [1]',
              'intent': 'ai_consult',
              'prescription_mode': false,
              'retrieval_status': 'partial',
              'sources': [
                {
                  'id': 1,
                  'kind': 'database',
                  'title': 'Cục Quản lý Dược',
                  'url': 'https://dav.gov.vn/thuoc',
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
      final container = ProviderContainer(
        overrides: [chatbotRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      final bytes = Uint8List.fromList(
        base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+aS3sAAAAASUVORK5CYII=',
        ),
      );
      final original = AiMessage(
        id: 'user',
        text: 'Tra cứu ảnh thuốc này',
        isMe: true,
        time: DateTime.now(),
        imageBytes: bytes,
        imageName: 'label.png',
        imageMimeType: 'image/png',
      );
      container.read(aiChatProvider.notifier).addMessage(original);
      container
          .read(aiChatProvider.notifier)
          .addMessage(
            AiMessage(
              id: 'reply',
              text: 'Phản hồi cũ',
              isMe: false,
              time: DateTime.now(),
              replyTo: original.id,
            ),
          );
      await showScreen(tester, container);
      await tester.enterText(find.byType(TextField), 'Bản nháp chưa gửi');
      await tester.tap(find.byTooltip('Thử lại'));
      await tester.pumpAndSettle();
      expect(sent, hasLength(1));
      expect(
        sent.single['image_data'],
        'data:image/png;base64,${base64Encode(bytes)}',
      );
      expect(sent.single['message'], original.text);
      expect(sent.single['revoke_prescription_access'], isTrue);
      expect(sent.single.containsKey('prescription_context'), isFalse);
      expect(
        container.read(aiChatProvider).where((message) => message.isMe),
        hasLength(1),
      );
      expect(
        container.read(aiChatProvider).first.sources.single.title,
        'Cục Quản lý Dược',
      );
      expect(find.text('Bản nháp chưa gửi'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'denied microphone permission shows explanation and preserves typing',
    (tester) async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            speechChannel,
            (call) async => call.method == 'initialize' ? false : null,
          );
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await showScreen(tester, container);
      await tester.enterText(find.byType(TextField), 'Câu hỏi đang nhập');
      await tester.tap(microphoneButton);
      await tester.pumpAndSettle();
      expect(find.textContaining('quyền microphone'), findsOneWidget);
      expect(find.text('Câu hỏi đang nhập'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'missing Vietnamese locale in the device list still requests vi-VN, never English',
    (tester) async {
      String? requestedLocale;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(speechChannel, (call) async {
            if (call.method == 'initialize') return true;
            if (call.method == 'locales') return ['en_US:English'];
            if (call.method == 'listen') {
              requestedLocale = (call.arguments as Map)['localeId'] as String?;
            }
            return null;
          });
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await showScreen(tester, container);
      await tester.tap(microphoneButton);
      await tester.pump();
      expect(requestedLocale, 'vi-VN');
      expect(find.textContaining('chưa hỗ trợ nhận dạng tiếng Việt'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'voice can be stopped, edited, cancelled and sent only after review',
    (tester) async {
      final calls = <String>[];
      final sent = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(speechChannel, (call) async {
            calls.add(call.method);
            if (call.method == 'initialize') return true;
            if (call.method == 'locales') return ['vi_VN:Vietnamese'];
            if (call.method == 'listen') return true;
            return null;
          });
      final container = ProviderContainer(
        overrides: [
          chatbotRepositoryProvider.overrideWithValue(
            ChatbotRepository(
              baseUrl: 'https://chat.test',
              client: MockClient((request) async {
                sent.add(
                  (jsonDecode(request.body) as Map)['message'] as String,
                );
                return http.Response(
                  jsonEncode({
                    'reply': 'Đã nhận câu hỏi.',
                    'intent': 'ai_consult',
                    'prescription_mode': false,
                  }),
                  200,
                );
              }),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      await showScreen(tester, container);
      await tester.enterText(find.byType(TextField), 'Tra cứu');
      await tester.tap(microphoneButton);
      await tester.pump();
      await speechEvent(tester, 'notifyStatus', 'listening');
      await speechEvent(tester, 'textRecognition', transcript('Panadol'));
      expect(sent, isEmpty);
      await tester.tap(activeMicrophoneButton);
      await tester.pump();
      expect(calls, contains('stop'));
      await speechEvent(tester, 'notifyStatus', 'done');
      await tester.enterText(find.byType(TextField), 'Tra cứu Paracetamol');
      await tester.tap(microphoneButton);
      await tester.pump();
      await speechEvent(tester, 'notifyStatus', 'listening');
      await speechEvent(
        tester,
        'textRecognition',
        transcript('bản chép sẽ hủy'),
      );
      await tester.tap(find.byTooltip('Hủy nhận dạng'));
      await tester.pump();
      await speechEvent(
        tester,
        'textRecognition',
        transcript('kết quả đến muộn', finalResult: true),
      );
      expect(find.text('Tra cứu Paracetamol'), findsOneWidget);
      expect(calls, contains('cancel'));
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();
      expect(sent, ['Tra cứu Paracetamol']);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('recognition failure restores a usable composer', (tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(speechChannel, (call) async {
          if (call.method == 'initialize') return true;
          if (call.method == 'locales') return ['vi_VN:Vietnamese'];
          if (call.method == 'listen') return true;
          return null;
        });
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await showScreen(tester, container);
    await tester.tap(microphoneButton);
    await tester.pump();
    await speechEvent(tester, 'notifyStatus', 'listening');
    await speechEvent(
      tester,
      'notifyError',
      jsonEncode({'errorMsg': 'error_network', 'permanent': true}),
    );
    await tester.pump();
    expect(find.textContaining('Không thể nhận dạng'), findsOneWidget);
    expect(microphoneButton, findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Nhập bằng bàn phím');
    expect(find.text('Nhập bằng bàn phím'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'citation opens the exact supplied evidence rather than a generated URL',
    (tester) async {
      const source = ChatSource(
        id: 1,
        kind: 'prescription',
        title: 'Đơn đã chia sẻ',
        excerpt: 'Liều trong đơn đã chia sẻ',
      );
      await tester.pumpWidget(
        app(
          const Scaffold(
            body: CitedReply(text: 'Theo đơn [1]', sources: [source]),
          ),
        ),
      );
      await tester.tap(find.text('[1]'));
      await tester.pumpAndSettle();
      expect(find.text(source.excerpt), findsOneWidget);
      expect(find.text(source.title), findsOneWidget);
    },
  );
}
