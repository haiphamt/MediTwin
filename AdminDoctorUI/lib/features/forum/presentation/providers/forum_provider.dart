import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/community_api.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/forum_entities.dart';
import '../../domain/repositories/forum_repository.dart';
import '../../data/repositories/forum_repository_impl.dart';

final forumRepoProvider = Provider<ForumRepository>((ref) {
  ref.watch(authProvider.select((state) => state.user?.userID));
  return ForumRepositoryImpl(api: ref.watch(communityApiProvider));
});

class ForumState {
  final bool isLoading;
  final List<Post>? posts;
  final String? error;
  final String currentFilter;
  final String query;
  final bool hasMore;
  final bool isLoadingMore;

  const ForumState({
    this.isLoading = false,
    this.posts,
    this.error,
    this.currentFilter = 'all',
    this.query = '',
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  ForumState copyWith({
    bool? isLoading,
    List<Post>? posts,
    String? error,
    String? currentFilter,
    String? query,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return ForumState(
      isLoading: isLoading ?? this.isLoading,
      posts: posts ?? this.posts,
      error: error,
      currentFilter: currentFilter ?? this.currentFilter,
      query: query ?? this.query,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class ForumNotifier extends Notifier<ForumState> {
  int _request = 0;
  bool _disposed = false;
  @override
  ForumState build() {
    ref.watch(forumRepoProvider);
    _disposed = false;
    ++_request;
    ref.onDispose(() => _disposed = true);
    Future.microtask(() => loadPosts());
    return const ForumState(isLoading: true);
  }

  Future<void> loadPosts({
    String? filter,
    String? query,
    bool silent = false,
  }) async {
    if (silent && (state.isLoading || state.isLoadingMore)) return;
    final request = ++_request;
    final newFilter = filter ?? state.currentFilter;
    final newQuery = query ?? state.query;
    state = state.copyWith(
      isLoading: !silent,
      currentFilter: newFilter,
      query: newQuery,
      isLoadingMore: false,
      error: null,
    );
    try {
      final posts = await ref
          .read(forumRepoProvider)
          .getPosts(filter: newFilter, query: newQuery);
      if (_disposed || request != _request) return;
      final previous = state.posts ?? <Post>[];
      final merged = silent && previous.length > posts.length
          ? [
              ...posts,
              ...previous.where(
                (old) => !posts.any((post) => post.postID == old.postID),
              ),
            ]
          : posts;
      state = state.copyWith(
        isLoading: false,
        posts: merged,
        hasMore: silent && previous.length > 30
            ? state.hasMore
            : posts.length == 30,
      );
    } catch (e) {
      if (_disposed || request != _request) return;
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  Future<void> loadMorePosts() async {
    if (_disposed || state.isLoading || state.isLoadingMore || !state.hasMore)
      return;
    final request = _request;
    state = state.copyWith(isLoadingMore: true);
    try {
      final posts = await ref
          .read(forumRepoProvider)
          .getPosts(
            filter: state.currentFilter,
            query: state.query,
            offset: state.posts?.length ?? 0,
          );
      if (_disposed || request != _request) return;
      state = state.copyWith(
        isLoadingMore: false,
        posts: <String, Post>{
          for (final post in [...?state.posts, ...posts]) post.postID: post,
        }.values.toList(),
        hasMore: posts.length == 30,
      );
    } catch (error) {
      if (!_disposed && request == _request)
        state = state.copyWith(isLoadingMore: false, error: error.toString());
    }
  }
}

final forumProvider = NotifierProvider<ForumNotifier, ForumState>(
  ForumNotifier.new,
);

// For detail screen
class PostDetailState {
  final bool isLoading;
  final Post? post;
  final List<Comment>? comments;
  final String? error;

  const PostDetailState({
    this.isLoading = false,
    this.post,
    this.comments,
    this.error,
  });

  PostDetailState copyWith({
    bool? isLoading,
    Post? post,
    List<Comment>? comments,
    String? error,
  }) {
    return PostDetailState(
      isLoading: isLoading ?? this.isLoading,
      post: post ?? this.post,
      comments: comments ?? this.comments,
      error: error,
    );
  }
}

final postDetailProvider = StateNotifierProvider.autoDispose
    .family<PostDetailNotifier, PostDetailState, String>((ref, postID) {
      ref.watch(forumRepoProvider);
      return PostDetailNotifier(ref, postID);
    });

class PostDetailNotifier extends StateNotifier<PostDetailState> {
  final Ref ref;
  final String postID;
  bool _loading = false;
  bool _submitting = false;

  PostDetailNotifier(this.ref, this.postID)
    : super(const PostDetailState(isLoading: true)) {
    loadDetails();
  }

  Future<void> loadDetails({bool silent = false}) async {
    if (_loading || !mounted) return;
    _loading = true;
    state = state.copyWith(isLoading: !silent, error: null);
    try {
      final repo = ref.read(forumRepoProvider);
      final post = await repo.getPostDetails(postID);
      final comments = await repo.getComments(postID);
      if (!mounted) return;
      state = state.copyWith(isLoading: false, post: post, comments: comments);
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
    } finally {
      _loading = false;
    }
  }

  Future<bool> submitComment(String content, {String? parentCommentID}) async {
    if (_submitting || content.trim().isEmpty) return false;
    _submitting = true;
    try {
      final repo = ref.read(forumRepoProvider);
      await repo.submitComment(
        postID,
        content,
        parentCommentID: parentCommentID,
      );

      if (!mounted) return true;
      await loadDetails(silent: true);
      if (mounted) ref.read(forumProvider.notifier).loadPosts();
      return true;
    } catch (e) {
      if (mounted)
        state = state.copyWith(
          error: e.toString().replaceAll('Exception: ', ''),
        );
      return false;
    } finally {
      _submitting = false;
    }
  }

  Future<void> toggleLike() async {
    if (_submitting) return;
    _submitting = true;
    try {
      await ref.read(forumRepoProvider).toggleLike(postID);
      if (mounted) await loadDetails(silent: true);
    } catch (e) {
      if (mounted) state = state.copyWith(error: e.toString());
    } finally {
      _submitting = false;
    }
  }
}
