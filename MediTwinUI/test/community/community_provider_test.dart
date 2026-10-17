import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meditwin/features/community/domain/models/community_post_model.dart';
import 'package:meditwin/features/community/domain/repositories/community_repository.dart';
import 'package:meditwin/features/community/presentation/providers/community_provider.dart';

CommunityPost post(String id) => CommunityPost(
  id: id,
  authorName: 'Thành viên',
  authorRole: 'patient',
  time: '',
  tag: '',
  title: id,
  content: id,
  likes: 0,
);

class DeferredRepository extends CommunityRepository {
  final initial = Completer<List<CommunityPost>>();
  final filtered = Completer<List<CommunityPost>>();
  final events = StreamController<Map<String, dynamic>>.broadcast();
  bool read = false;
  int messageLoads = 0;

  @override
  Future<List<CommunityPost>> getPosts({
    String? query,
    String? topicId,
    String filter = 'all',
    int offset = 0,
    int limit = 30,
  }) => query == null
      ? initial.future
      : offset == 0
      ? filtered.future
      : Future.value(List.generate(30, (index) => post('older-$index')));

  @override
  Stream<Map<String, dynamic>> watchEvents() => events.stream;

  @override
  Future<List<CommunityMessage>> getMessages(
    String conversationId, {
    DateTime? before,
    int limit = 100,
  }) async {
    messageLoads++;
    return [
      CommunityMessage(
        id: 'message',
        senderId: 'patient',
        senderName: 'Bệnh nhân',
        content: 'Xin chào',
        createdAt: DateTime(2026, 10, 16),
        isRead: read,
      ),
    ];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  for (final staleFails in [false, true]) {
    test(
      'new filtered state survives initial ${staleFails ? 'error' : 'success'} completing last',
      () async {
        final repository = DeferredRepository();
        final container = ProviderContainer(
          overrides: [
            communityRepositoryProvider.overrideWithValue(repository),
          ],
        );
        addTearDown(container.dispose);
        addTearDown(repository.events.close);
        final initialBuild = container.read(communityPostsProvider.future);
        final notifier = container.read(communityPostsProvider.notifier);
        final search = notifier.loadPosts(query: 'latest', filter: 'answered');
        repository.filtered.complete([post('filtered')]);
        await search;
        expect(
          container.read(communityPostsProvider).requireValue.single.id,
          'filtered',
        );

        if (staleFails) {
          repository.initial.completeError(StateError('stale request failed'));
        } else {
          repository.initial.complete([post('initial')]);
        }
        await initialBuild;
        await container.pump();
        expect(
          container.read(communityPostsProvider).requireValue.single.id,
          'filtered',
        );
        expect(notifier.hasMore, isFalse);
      },
    );
  }

  test(
    'late initial response preserves pages loaded for the newer filter',
    () async {
      final repository = DeferredRepository();
      final container = ProviderContainer(
        overrides: [communityRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      addTearDown(repository.events.close);
      final initialBuild = container.read(communityPostsProvider.future);
      final notifier = container.read(communityPostsProvider.notifier);
      final search = notifier.loadPosts(query: 'latest');
      repository.filtered.complete(
        List.generate(30, (index) => post('filtered-$index')),
      );
      await search;
      await notifier.loadMore();
      expect(container.read(communityPostsProvider).requireValue.length, 60);

      repository.initial.complete([post('initial')]);
      await initialBuild;
      await container.pump();
      expect(container.read(communityPostsProvider).requireValue.length, 60);
      expect(notifier.hasMore, isTrue);
    },
  );

  test(
    'read event refreshes outgoing read marks only for its conversation',
    () async {
      final repository = DeferredRepository();
      final container = ProviderContainer(
        overrides: [communityRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      addTearDown(repository.events.close);
      final provider = communityMessagesProvider('conversation');
      final subscription = container.listen(provider, (_, _) {});
      addTearDown(subscription.close);
      expect((await container.read(provider.future)).single.isRead, isFalse);
      await container.pump();
      repository.events.add({
        'type': 'conversation.read',
        'conversation_id': 'another',
      });
      await container.pump();
      expect(repository.messageLoads, 1);

      repository.read = true;
      repository.events.add({
        'type': 'conversation.read',
        'conversation_id': 'conversation',
      });
      await container.pump();
      expect((await container.read(provider.future)).single.isRead, isTrue);
      expect(repository.messageLoads, 2);
    },
  );
}
