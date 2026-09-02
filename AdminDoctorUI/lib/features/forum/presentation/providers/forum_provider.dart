import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/forum_entities.dart';
import '../../domain/repositories/forum_repository.dart';
import '../../data/repositories/forum_repository_impl.dart';
import '../../data/repositories/forum_repository_mock_impl.dart';

final forumRepoProvider = Provider<ForumRepository>((ref) {
  final user = ref.watch(authProvider).user;
  if (AppConstants.useMockData) {
    return ForumRepositoryMockImpl(currentUserID: user?.userID ?? 'unknown');
  }
  return ForumRepositoryImpl();
});

class ForumState {
  final bool isLoading;
  final List<Post>? posts;
  final String? error;
  final String currentFilter;

  const ForumState({
    this.isLoading = false,
    this.posts,
    this.error,
    this.currentFilter = 'all',
  });

  ForumState copyWith({
    bool? isLoading,
    List<Post>? posts,
    String? error,
    String? currentFilter,
  }) {
    return ForumState(
      isLoading: isLoading ?? this.isLoading,
      posts: posts ?? this.posts,
      error: error,
      currentFilter: currentFilter ?? this.currentFilter,
    );
  }
}

class ForumNotifier extends Notifier<ForumState> {
  @override
  ForumState build() {
    Future.microtask(() => loadPosts());
    return const ForumState(isLoading: true);
  }

  Future<void> loadPosts({String? filter}) async {
    final newFilter = filter ?? state.currentFilter;
    state = state.copyWith(
      isLoading: true,
      currentFilter: newFilter,
      error: null,
    );
    try {
      final posts = await ref
          .read(forumRepoProvider)
          .getPosts(filter: newFilter);
      state = state.copyWith(isLoading: false, posts: posts);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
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

final postDetailProvider =
    StateNotifierProvider.family<PostDetailNotifier, PostDetailState, String>((
      ref,
      postID,
    ) {
      return PostDetailNotifier(ref, postID);
    });

class PostDetailNotifier extends StateNotifier<PostDetailState> {
  final Ref ref;
  final String postID;

  PostDetailNotifier(this.ref, this.postID)
    : super(const PostDetailState(isLoading: true)) {
    loadDetails();
  }

  Future<void> loadDetails() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final repo = ref.read(forumRepoProvider);
      final post = await repo.getPostDetails(postID);
      final comments = await repo.getComments(postID);
      state = state.copyWith(isLoading: false, post: post, comments: comments);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  Future<void> submitComment(String content, {String? parentCommentID}) async {
    try {
      final repo = ref.read(forumRepoProvider);
      final newComment = await repo.submitComment(
        postID,
        content,
        parentCommentID: parentCommentID,
      );

      // Update local comments list
      if (state.comments != null) {
        List<Comment> updatedComments = List.from(state.comments!);

        if (parentCommentID == null) {
          updatedComments.insert(0, newComment);
        } else {
          // Add to nested replies.
          // Due to nested nature, we'll just reload details for simplicity and correctness in Mock.
          await loadDetails();
          return;
        }

        state = state.copyWith(comments: updatedComments);
      }
    } catch (e) {
      state = state.copyWith(error: e.toString().replaceAll('Exception: ', ''));
    }
  }
}
