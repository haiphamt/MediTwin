import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/community_post_model.dart';
import '../../domain/repositories/community_repository.dart';
import '../../data/repositories/mock_community_repository.dart';

final communityRepositoryProvider = Provider<CommunityRepository>((ref) {
  return MockCommunityRepositoryImpl();
});

class CommunityPostsNotifier extends AsyncNotifier<List<CommunityPost>> {
  CommunityRepository get _repository => ref.read(communityRepositoryProvider);

  @override
  FutureOr<List<CommunityPost>> build() async {
    return _repository.getPosts();
  }

  Future<void> loadPosts() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.getPosts());
  }

  Future<void> addPost(CommunityPost post) async {
    try {
      await _repository.addPost(post);
      if (state.hasValue) {
        state = AsyncData([post, ...state.value!]);
      }
    } catch (e) {
      loadPosts();
    }
  }

  Future<void> deletePost(String id) async {
    try {
      await _repository.deletePost(id);
      if (state.hasValue) {
        final current = List<CommunityPost>.from(state.value!);
        current.removeWhere((p) => p.id == id);
        state = AsyncData(current);
      }
    } catch (e) {
      loadPosts();
    }
  }

  Future<void> toggleLike(String id) async {
    try {
      // Optimistic update
      if (state.hasValue) {
        final current = List<CommunityPost>.from(state.value!);
        final idx = current.indexWhere((p) => p.id == id);
        if (idx != -1) {
          final post = current[idx];
          final newLiked = !post.isLiked;
          final newLikes = newLiked ? post.likes + 1 : post.likes - 1;
          current[idx] = post.copyWith(isLiked: newLiked, likes: newLikes);
          state = AsyncData(current);
        }
      }
      await _repository.toggleLike(id);
    } catch (e) {
      loadPosts();
    }
  }

  Future<void> addComment(String postId, String comment) async {
    try {
      await _repository.addComment(postId, comment);
      if (state.hasValue) {
        final current = List<CommunityPost>.from(state.value!);
        final idx = current.indexWhere((p) => p.id == postId);
        if (idx != -1) {
          final post = current[idx];
          final updatedComments = List<String>.from(post.comments)
            ..add(comment);
          current[idx] = post.copyWith(comments: updatedComments);
          state = AsyncData(current);
        }
      }
    } catch (e) {
      loadPosts();
    }
  }
}

final communityPostsProvider =
    AsyncNotifierProvider<CommunityPostsNotifier, List<CommunityPost>>(() {
      return CommunityPostsNotifier();
    });
