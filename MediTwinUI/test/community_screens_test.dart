import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meditwin/core/theme/app_theme.dart';
import 'package:meditwin/features/community/domain/models/community_post_model.dart';
import 'package:meditwin/features/community/domain/repositories/community_repository.dart';
import 'package:meditwin/features/community/presentation/providers/community_provider.dart';
import 'package:meditwin/features/community/presentation/screens/chat_screen.dart';
import 'package:meditwin/features/community/presentation/screens/community_screen.dart';
import 'package:meditwin/features/community/presentation/screens/create_post_screen.dart';
import 'package:meditwin/features/community/presentation/screens/post_detail_screen.dart';
import 'package:meditwin/l10n/app_localizations.dart';

final _previewKey = GlobalKey();

class TestCommunityRepository extends CommunityRepository {
  bool failWrites = false;
  Completer<List<CommunityPost>>? pendingPosts;
  String? searchedQuery;
  String? searchedTopic;
  String status = 'active';
  bool incoming = false;
  bool? responded;
  int sends = 0;
  List<CommunityMessage> messages = [];
  String? attachmentSent;
  DateTime? olderBefore;
  final post = CommunityPost(
    id: 'post-1',
    authorId: 'patient',
    authorName: 'Nguyễn Thanh',
    authorRole: 'Thành viên',
    time: '16/10/2026 09:00',
    tag: 'Dinh dưỡng',
    topicId: 'nutrition',
    title: 'Chia sẻ cách chăm sóc sức khỏe mỗi ngày',
    content: 'Những kinh nghiệm chăm sóc sức khỏe và chế độ dinh dưỡng.',
    likes: 3,
    comments: [
      CommunityComment(
        id: 'comment-1',
        authorId: 'doctor',
        authorName: 'BS. Trần Ngọc',
        content: 'Cảm ơn bạn đã chia sẻ kinh nghiệm.',
        createdAt: DateTime(2026, 10, 16),
        isVerifiedDoctor: true,
      ),
    ],
  );
  @override
  Future<List<CommunityTopic>> getTopics() async => [
    const CommunityTopic(id: 'nutrition', name: 'Dinh dưỡng'),
  ];
  @override
  Future<List<CommunityPost>> getPosts({
    String? query,
    String? topicId,
    String filter = 'all',
    int offset = 0,
    int limit = 30,
  }) async {
    searchedQuery = query;
    searchedTopic = topicId;
    if (pendingPosts != null) return pendingPosts!.future;
    return query == 'missing' ? [] : [post];
  }

  @override
  Future<CommunityPost> getPost(String id) async => post;
  @override
  Future<CommunityPost> createPost({
    required String topicId,
    required String title,
    required String content,
  }) async {
    if (failWrites) throw StateError('offline');
    return post;
  }

  @override
  Future<CommunityComment> addComment(String postId, String content) async {
    if (failWrites) throw StateError('offline');
    return post.comments.first;
  }

  @override
  Future<CommunityConversation> getConversation(String id) async =>
      CommunityConversation(
        id: id,
        doctorId: 'doctor',
        doctorName: 'BS. Trần Ngọc',
        doctorSpecialty: 'Nội khoa',
        status: status,
        requestedByDoctor: incoming,
      );
  @override
  Future<List<CommunityConversation>> getConversations() async => [];
  @override
  Future<List<CommunityDoctor>> getDoctors() async => [];
  @override
  Future<List<CommunityMessage>> getMessages(
    String conversationId, {
    DateTime? before,
    int limit = 100,
  }) async {
    olderBefore = before;
    return before == null
        ? messages
        : [
            CommunityMessage(
              id: 'old-message',
              senderId: 'doctor',
              senderName: 'BS. Trần Ngọc',
              content: 'Older consultation message',
              createdAt: DateTime(2026, 10, 15),
            ),
          ];
  }

  @override
  Future<List<CommunityAttachment>> getAttachments() async => [
    const CommunityAttachment(
      id: 'rx-1',
      type: 'prescription_card',
      title: 'Đơn thuốc của tôi',
      subtitle: '16/10/2026',
    ),
  ];
  @override
  Future<void> reportPost(String postId, String reason) async {
    if (failWrites) throw StateError('offline');
  }

  @override
  Future<CommunityMessage> sendMessage(
    String conversationId,
    String content, {
    String? attachmentType,
    String? attachmentId,
  }) async {
    if (failWrites) throw StateError('offline');
    sends++;
    attachmentSent = attachmentId;
    final sent = CommunityMessage(
      id: 'message-1',
      senderId: 'patient',
      senderName: 'Nguyễn Thanh',
      content: content,
      createdAt: DateTime(2026, 10, 16),
      attachmentType: attachmentType,
      attachmentId: attachmentId,
      attachmentSnapshot: attachmentType == null
          ? null
          : {
              'title': 'Đơn thuốc của tôi',
              'items': [
                {
                  'name': 'Amlodipine',
                  'strength': '5mg',
                  'dose_amount': 1,
                  'dose_unit': 'viên',
                },
              ],
            },
    );
    messages = [...messages, sent];
    return sent;
  }

  @override
  Future<void> respondToConversation(String id, bool accept) async {
    responded = accept;
    status = accept ? 'active' : 'rejected';
  }

  @override
  Future<void> markRead(String conversationId) async {}
  @override
  Stream<Map<String, dynamic>> watchEvents() => const Stream.empty();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> pumpCommunity(
  WidgetTester tester,
  Widget child,
  TestCommunityRepository repository, {
  double width = 390,
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 800);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        communityRepositoryProvider.overrideWithValue(repository),
        currentCommunityUserIdProvider.overrideWithValue('patient'),
        communityEventsProvider.overrideWith((ref) => const Stream.empty()),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.lightTheme,
        builder: (context, child) => RepaintBoundary(
          key: _previewKey,
          child: MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
        ),
        home: child,
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  setUpAll(() async {
    final font = FontLoader('Manrope')
      ..addFont(rootBundle.load('assets/fonts/Manrope-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Manrope-Bold.ttf'));
    await font.load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  testWidgets(
    'Forum loads, delegates search and topic to server, and shows empty result',
    (tester) async {
      final repository = TestCommunityRepository();
      await pumpCommunity(tester, const CommunityScreen(), repository);
      await tester.pumpAndSettle();
      expect(find.text(repository.post.title), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Dinh dưỡng'));
      await tester.pumpAndSettle();
      expect(repository.searchedTopic, 'nutrition');
      await tester.enterText(find.byType(TextField), 'missing');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(repository.searchedQuery, 'missing');
      expect(find.text('No matching results'), findsOneWidget);
    },
  );

  testWidgets('Forum exposes loading and recoverable error states', (
    tester,
  ) async {
    final repository = TestCommunityRepository()
      ..pendingPosts = Completer<List<CommunityPost>>();
    await pumpCommunity(tester, const CommunityScreen(), repository);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    repository.pendingPosts!.completeError(StateError('offline'));
    await tester.pumpAndSettle();
    expect(
      find.text('Could not load data. Check your connection and try again.'),
      findsOneWidget,
    );
    repository.pendingPosts = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text(repository.post.title), findsOneWidget);
  });

  testWidgets('Create post validates input and preserves failed draft', (
    tester,
  ) async {
    final repository = TestCommunityRepository()..failWrites = true;
    await pumpCommunity(tester, const CreatePostScreen(), repository);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Post'));
    await tester.tap(find.widgetWithText(FilledButton, 'Post'));
    await tester.pumpAndSettle();
    expect(find.text('Please select a category.'), findsOneWidget);
    expect(find.text('Title must have at least 5 characters.'), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dinh dưỡng').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('community-post-title')),
      'My health question',
    );
    await tester.enterText(
      find.byKey(const ValueKey('community-post-content')),
      'A detailed question to share with the community.',
    );
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Post'));
    await tester.tap(find.widgetWithText(FilledButton, 'Post'));
    await tester.pumpAndSettle();
    expect(find.text('My health question'), findsOneWidget);
    expect(
      find.text('A detailed question to share with the community.'),
      findsOneWidget,
    );
    expect(find.text('Bad state: offline'), findsOneWidget);
  });

  testWidgets('Comments show verified author and retain text on failure', (
    tester,
  ) async {
    final repository = TestCommunityRepository()..failWrites = true;
    await pumpCommunity(
      tester,
      const PostDetailScreen(postId: 'post-1'),
      repository,
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Verified doctor'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('BS. Trần Ngọc'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('community-comment-input')),
      'My comment draft',
    );
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    expect(find.text('My comment draft'), findsOneWidget);
  });

  testWidgets(
    'Incoming request requires acceptance before composing messages',
    (tester) async {
      final repository = TestCommunityRepository()
        ..status = 'pending'
        ..incoming = true;
      await pumpCommunity(
        tester,
        const ChatScreen(conversationId: 'conversation-1'),
        repository,
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('community-message-input')),
        findsNothing,
      );
      await tester.tap(find.text('Accept'));
      await tester.pumpAndSettle();
      expect(repository.responded, true);
      expect(
        find.byKey(const ValueKey('community-message-input')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Message failure retains draft and retry clears it after persistence',
    (tester) async {
      final repository = TestCommunityRepository()..failWrites = true;
      await pumpCommunity(
        tester,
        const ChatScreen(conversationId: 'conversation-1'),
        repository,
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('community-message-input')),
        'Message draft',
      );
      await tester.tap(find.byTooltip('Send'));
      await tester.pumpAndSettle();
      expect(find.text('Message draft'), findsOneWidget);
      repository.failWrites = false;
      await tester.tap(find.byTooltip('Send'));
      await tester.pumpAndSettle();
      expect(repository.sends, 1);
      expect(
        tester
            .widget<TextField>(
              find.byKey(const ValueKey('community-message-input')),
            )
            .controller!
            .text,
        isEmpty,
      );
    },
  );

  testWidgets('Report keeps reason when submission fails', (tester) async {
    final repository = TestCommunityRepository()..failWrites = true;
    await pumpCommunity(
      tester,
      const PostDetailScreen(postId: 'post-1'),
      repository,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Post options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Report violation'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField),
      'Spam and misleading information',
    );
    await tester.tap(find.widgetWithText(TextButton, 'Send'));
    await tester.pumpAndSettle();
    expect(find.text('Spam and misleading information'), findsOneWidget);
    expect(find.text('Bad state: offline'), findsOneWidget);
  });

  testWidgets(
    'Owned prescription needs confirmation and renders shared snapshot',
    (tester) async {
      final repository = TestCommunityRepository();
      await pumpCommunity(
        tester,
        const ChatScreen(conversationId: 'conversation-1'),
        repository,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Share Medical Record'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Đơn thuốc của tôi'));
      await tester.pumpAndSettle();
      expect(repository.attachmentSent, isNull);
      await tester.tap(find.text('Send Record'));
      await tester.pumpAndSettle();
      expect(repository.attachmentSent, 'rx-1');
      expect(find.text('Amlodipine 5mg'), findsOneWidget);
    },
  );

  testWidgets(
    'Older history uses timestamp cursor and retains latest messages',
    (tester) async {
      final repository = TestCommunityRepository()
        ..messages = List.generate(
          100,
          (index) => CommunityMessage(
            id: 'message-$index',
            senderId: 'patient',
            senderName: 'Nguyễn Thanh',
            content: 'Message $index',
            createdAt: DateTime(2026, 10, 16, 9, index),
          ),
        );
      await pumpCommunity(
        tester,
        const ChatScreen(conversationId: 'conversation-1'),
        repository,
      );
      await tester.pumpAndSettle();
      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Older messages'),
        -600,
        scrollable: scrollable,
        maxScrolls: 50,
      );
      await tester.tap(find.text('Older messages'));
      await tester.pumpAndSettle();
      expect(repository.olderBefore, DateTime(2026, 10, 16, 9));
      await tester.scrollUntilVisible(
        find.text('Older consultation message'),
        -300,
        scrollable: scrollable,
      );
      expect(find.text('Older consultation message'), findsOneWidget);
    },
  );

  for (final width in [320.0, 900.0]) {
    testWidgets('Community screens fit ${width.toInt()}dp with large text', (
      tester,
    ) async {
      final repository = TestCommunityRepository()
        ..messages = [
          CommunityMessage(
            id: 'example-message',
            senderId: 'doctor',
            senderName: 'BS. Trần Ngọc',
            content:
                'Bạn có thể chia sẻ thêm về triệu chứng và thời điểm bắt đầu không?',
            createdAt: DateTime(2026, 10, 16, 9),
          ),
        ];
      for (final screen in [
        const CommunityScreen(),
        const CreatePostScreen(),
        const PostDetailScreen(postId: 'post-1'),
        const ChatScreen(conversationId: 'conversation-1'),
      ]) {
        await pumpCommunity(
          tester,
          screen,
          repository,
          width: width,
          textScale: width == 320 ? 2 : 1,
        );
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: '${screen.runtimeType} at $width',
        );
        if (width == 320 && Platform.environment['CAPTURE_COMMUNITY'] == '1') {
          debugDisableShadows = false;
          await tester.pump();
          final boundary =
              _previewKey.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          await tester.runAsync(() async {
            final image = await boundary.toImage();
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final file = File(
              'build/community-preview-${screen.runtimeType}-320.png',
            );
            await file.parent.create(recursive: true);
            await file.writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
          debugDisableShadows = true;
        }
        await tester.pumpWidget(const SizedBox());
      }
    });
  }
}
