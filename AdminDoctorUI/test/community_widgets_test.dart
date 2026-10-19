import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meditwin/features/forum/data/repositories/forum_repository_mock_impl.dart';
import 'package:meditwin/features/forum/domain/entities/forum_entities.dart';
import 'package:meditwin/features/forum/presentation/providers/forum_provider.dart';
import 'package:meditwin/features/forum/presentation/screens/forum_detail_screen.dart';
import 'package:meditwin/features/chat/data/repositories/chat_repository_mock_impl.dart';
import 'package:meditwin/features/chat/domain/entities/chat_entities.dart';
import 'package:meditwin/features/chat/presentation/providers/chat_provider.dart';
import 'package:meditwin/features/chat/presentation/screens/chat_detail_screen.dart';
import 'package:meditwin/features/chat/presentation/screens/chat_new_screen.dart';

final samplePost = Post(
  postID: 'post',
  authorUserID: 'patient',
  authorName: 'Nguyễn Thị Bệnh Nhân Có Họ Và Tên Rất Dài',
  authorRole: 'patient',
  isAuthorVerified: false,
  topicID: 'topic',
  topicName: 'Sức khỏe gia đình và cộng đồng',
  postType: 'question',
  title: 'Chế độ sinh hoạt phù hợp cho gia đình',
  content:
      'Tôi muốn hỏi thêm về cách theo dõi sức khỏe hằng ngày cho người thân.',
  status: 'active',
  createdAt: DateTime(2026, 10, 16, 14),
  updatedAt: DateTime(2026, 10, 16, 14),
  commentCount: 0,
  hasDoctorReply: false,
  isAnsweredByMe: false,
);

class ForumFixture extends ForumRepositoryMockImpl {
  ForumFixture() : super(currentUserID: 'doctor');
  @override
  Future<Post> getPostDetails(String postID) async => samplePost;
  @override
  Future<List<Comment>> getComments(String postID) async => [];
  @override
  Future<Comment> submitComment(
    String postID,
    String content, {
    String? parentCommentID,
  }) async => throw Exception('Không thể gửi. Vui lòng thử lại.');
}

class ChatFixture extends ChatRepositoryMockImpl {
  ChatFixture() : super(currentUserID: 'doctor');
  @override
  Future<Conversation> getConversationDetails(String conversationID) async =>
      Conversation(
        conversationID: 'conversation',
        initiatorUserID: 'patient',
        recipientUserID: 'doctor',
        status: 'active',
        createdAt: DateTime(2026, 10, 16),
        partnerName: 'Nguyễn Thị Bệnh Nhân Có Họ Và Tên Rất Dài',
      );
  @override
  Future<List<Message>> getMessages(
    String conversationID, {
    DateTime? before,
  }) async => [
    Message(
      messageID: 'message',
      conversationID: 'conversation',
      senderUserID: 'patient',
      content: 'Chào bác sĩ, tôi cần được tư vấn.',
      sentAt: DateTime(2026, 10, 16, 14, 30),
      isRead: true,
    ),
  ];
  @override
  Future<void> markAsRead(String conversationID) async {}
  @override
  Future<Message> sendMessage(String conversationID, String content) async =>
      throw Exception('Không thể gửi. Vui lòng thử lại.');
  @override
  Future<List<PatientSearchResult>> searchPatients(String query) async => [
    const PatientSearchResult(
      userID: 'patient',
      fullName: 'Nguyễn Thị Bệnh Nhân Có Họ Và Tên Rất Dài',
    ),
  ];
}

Future<void> capture(WidgetTester tester, String name) async {
  if (!const bool.fromEnvironment('COMMUNITY_CAPTURE_PREVIEWS')) return;
  await tester.runAsync(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('preview')),
    );
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final output = File('build/community-previews/$name.png');
    await output.parent.create(recursive: true);
    await output.writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    const fontPath = String.fromEnvironment('COMMUNITY_PREVIEW_FONT');
    if (fontPath.isNotEmpty) {
      final font = FontLoader('Roboto')
        ..addFont(
          File(
            fontPath,
          ).readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
        );
      await font.load();
      final icons = FontLoader('MaterialIcons')
        ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
      await icons.load();
    }
  });
  for (final width in [320.0, 768.0]) {
    testWidgets(
      'forum ${width.toInt()}dp retains draft on failed send without overflow',
      (tester) async {
        tester.view.physicalSize = Size(width, 760);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [forumRepoProvider.overrideWithValue(ForumFixture())],
            child: MaterialApp(
              home: RepaintBoundary(
                key: const ValueKey('preview'),
                child: const ForumDetailScreen(postID: 'post'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await capture(tester, 'forum-${width.toInt()}');
        await tester.enterText(
          find.byType(TextField),
          'Câu trả lời cần được giữ lại',
        );
        await tester.tap(find.byIcon(Icons.send_rounded));
        await tester.pumpAndSettle();
        expect(find.text('Câu trả lời cần được giữ lại'), findsOneWidget);
        expect(find.textContaining('Không thể gửi'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets(
      'chat ${width.toInt()}dp retains draft on failed send without overflow',
      (tester) async {
        tester.view.physicalSize = Size(width, 760);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              chatRepoProvider.overrideWithValue(ChatFixture()),
              communityCurrentUserIdProvider.overrideWithValue('doctor'),
            ],
            child: MaterialApp(
              home: RepaintBoundary(
                key: const ValueKey('preview'),
                child: const ChatDetailScreen(conversationID: 'conversation'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await capture(tester, 'chat-${width.toInt()}');
        await tester.enterText(
          find.byType(TextField),
          'Tin nhắn cần được giữ lại',
        );
        await tester.tap(find.byIcon(Icons.send_rounded));
        await tester.pumpAndSettle();
        expect(find.text('Tin nhắn cần được giữ lại'), findsOneWidget);
        expect(find.textContaining('Không thể gửi'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  testWidgets(
    'new chat composes at 320dp with long patient name and visible keyboard',
    (tester) async {
      tester.view.physicalSize = const Size(320, 620);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [chatRepoProvider.overrideWithValue(ChatFixture())],
          child: const MaterialApp(
            home: RepaintBoundary(
              key: ValueKey('preview'),
              child: ChatNewScreen(),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'Nguyễn');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Nguyễn Thị'));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await capture(tester, 'new-chat-keyboard-320');
      await tester.pumpWidget(const SizedBox());
    },
  );
}
