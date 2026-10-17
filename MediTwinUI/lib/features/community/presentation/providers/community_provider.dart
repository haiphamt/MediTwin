import 'dart:async';
import '../../../../core/auth/auth_session.dart';
import '../../../auth/presentation/providers/user_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/community_post_model.dart';
import '../../domain/repositories/community_repository.dart';
import '../../data/repositories/community_repository_impl.dart';

final communityBaseUrlProvider = Provider<String>((ref) {
  const configured = String.fromEnvironment('MEDITWIN_API_URL');
  if (configured.isNotEmpty) return configured;
  return !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:8000'
      : 'http://localhost:8000';
});

final currentCommunityUserIdProvider = Provider<String>(
  (ref) => ref.watch(userProvider)?.id ?? '',
);

final communityRepositoryProvider = Provider<CommunityRepository>((ref) {
  // Recreate user-specific caches on sign-in/sign-out, never from a build-time identity.
  ref.watch(currentCommunityUserIdProvider);
  final repository = CommunityRepositoryImpl(
    baseUrl: ref.watch(communityBaseUrlProvider),
    session: authSession,
  );
  ref.onDispose(repository.dispose);
  return repository;
});

final communityEventsProvider =
    StreamProvider.autoDispose<Map<String, dynamic>>(
      (ref) => ref.watch(communityRepositoryProvider).watchEvents(),
    );
final communityTopicsProvider =
    FutureProvider.autoDispose<List<CommunityTopic>>(
      (ref) => ref.watch(communityRepositoryProvider).getTopics(),
    );
final communityDoctorsProvider =
    FutureProvider.autoDispose<List<CommunityDoctor>>(
      (ref) => ref.watch(communityRepositoryProvider).getDoctors(),
    );
final communityAttachmentsProvider =
    FutureProvider.autoDispose<List<CommunityAttachment>>(
      (ref) => ref.watch(communityRepositoryProvider).getAttachments(),
    );
final communityPostProvider = FutureProvider.autoDispose
    .family<CommunityPost, String>(
      (ref, id) => ref.watch(communityRepositoryProvider).getPost(id),
    );

class CommunityPostsNotifier extends AsyncNotifier<List<CommunityPost>> {
  String? _query;
  String? _topicId;
  String _filter = 'all';
  bool hasMore = false;
  bool _loadingMore = false;
  int _generation = 0;
  Future<List<CommunityPost>>? _latestRequest;

  Future<List<CommunityPost>> _latestResult(
    Future<List<CommunityPost>> request,
  ) async {
    while (true) {
      try {
        final posts = await request;
        if (identical(request, _latestRequest)) return posts;
      } catch (_) {
        if (identical(request, _latestRequest)) rethrow;
      }
      request = _latestRequest!;
    }
  }

  @override
  FutureOr<List<CommunityPost>> build() async {
    final generation = ++_generation;
    final repository = ref.watch(communityRepositoryProvider);
    final request = _latestRequest = Future.sync(
      () => repository.getPosts(
        query: _query,
        topicId: _topicId,
        filter: _filter,
      ),
    );
    // AsyncNotifier applies build's eventual result as well as explicit writes.
    // Follow a newer search even when the initial request finishes or fails last.
    final posts = await _latestResult(request);
    if (ref.mounted && generation == _generation) hasMore = posts.length == 30;
    return posts;
  }

  Future<void> loadPosts({
    String? query,
    String? topicId,
    String filter = 'all',
  }) async {
    _query = query;
    _topicId = topicId;
    _filter = filter;
    final generation = ++_generation;
    final request = _latestRequest = Future.sync(
      () => ref
          .read(communityRepositoryProvider)
          .getPosts(query: query, topicId: topicId, filter: filter),
    );
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => request);
    if (!ref.mounted || generation != _generation) return;
    hasMore = (result.asData?.value.length ?? 0) == 30;
    state = result;
  }

  Future<void> loadMore() async {
    if (_loadingMore || !hasMore || !state.hasValue) return;
    _loadingMore = true;
    final generation = _generation;
    final current = state.requireValue;
    try {
      final posts = await ref
          .read(communityRepositoryProvider)
          .getPosts(
            query: _query,
            topicId: _topicId,
            filter: _filter,
            offset: current.length,
          );
      if (!ref.mounted || generation != _generation) return;
      hasMore = posts.length == 30;
      final seen = current.map((post) => post.id).toSet();
      final merged = [...current, ...posts.where((post) => seen.add(post.id))];
      _latestRequest = Future.value(merged);
      state = AsyncData(merged);
    } finally {
      _loadingMore = false;
    }
  }
}

final communityPostsProvider =
    AsyncNotifierProvider<CommunityPostsNotifier, List<CommunityPost>>(
      CommunityPostsNotifier.new,
    );

final communityConversationsProvider =
    FutureProvider.autoDispose<List<CommunityConversation>>((ref) {
      ref.listen(communityEventsProvider, (_, next) {
        next.whenData((event) {
          if (event['type'] != 'ping') ref.invalidateSelf();
        });
      });
      return ref.watch(communityRepositoryProvider).getConversations();
    });
final communityConversationProvider = FutureProvider.autoDispose
    .family<CommunityConversation, String>((ref, id) {
      ref.listen(communityEventsProvider, (_, next) {
        next.whenData((event) {
          if (event['type'] == 'connection.restored' ||
              event['conversation_id'] == id) {
            ref.invalidateSelf();
          }
        });
      });
      return ref.watch(communityRepositoryProvider).getConversation(id);
    });
final communityMessagesProvider = FutureProvider.autoDispose
    .family<List<CommunityMessage>, String>((ref, id) {
      ref.listen(communityEventsProvider, (_, next) {
        next.whenData((event) {
          if (event['type'] == 'connection.restored' ||
              event['conversation_id'] == id) {
            ref.invalidateSelf();
          }
        });
      });
      return ref.watch(communityRepositoryProvider).getMessages(id);
    });
