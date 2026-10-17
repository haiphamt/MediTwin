import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/colors.dart';

import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/skeleton_widget.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/app_fade_slide.dart';
import '../../../../core/widgets/community_polling.dart';
import '../../domain/entities/forum_entities.dart';
import '../providers/forum_provider.dart';
import '../widgets/forum_filter_chips.dart';
import '../widgets/forum_post_card.dart';
import '../widgets/forum_create_dialog.dart';

class ForumScreen extends ConsumerStatefulWidget {
  const ForumScreen({super.key});

  @override
  ConsumerState<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends ConsumerState<ForumScreen>
    with CommunityPolling<ForumScreen> {
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    startCommunityPolling();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    stopCommunityPolling();
    super.dispose();
  }

  @override
  void refreshCommunity() =>
      ref.read(forumProvider.notifier).loadPosts(silent: true);

  void _search(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted)
        ref.read(forumProvider.notifier).loadPosts(query: value.trim());
    });
  }

  Future<void> _createPost() async {
    final post = await showDialog<Post>(
      context: context,
      builder: (_) => const ForumCreateDialog(),
    );
    if (!mounted || post == null) return;
    await ref.read(forumProvider.notifier).loadPosts();
    if (mounted) context.push('/forum/${post.postID}');
  }

  Future<void> _onRefresh() async {
    await ref.read(forumProvider.notifier).loadPosts();
  }

  @override
  Widget build(BuildContext context) {
    final forumState = ref.watch(forumProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: Column(
        children: [
          // Reuse AppHeader
          AppHeader(
            showNotifications: false,
            title: 'Diễn đàn',
            subtitle: 'Kết nối và thảo luận chuyên môn',
            variant: AppHeaderVariant.simple,
            showProfileIcon: false,
            showSearch: true,
            searchHint: 'Tìm kiếm câu hỏi, chuyên khoa...',
            onSearch: _search,
          ),

          // Filters
          ForumFilterChips(
            currentFilter: forumState.currentFilter,
            onFilterChanged: (value) =>
                ref.read(forumProvider.notifier).loadPosts(filter: value),
          ),

          // Feed List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              color: AppColors.primary,
              child: _buildBody(forumState),
            ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 84),
        child: FloatingActionButton(
          heroTag: 'forum_create',
          tooltip: 'Đăng bài chuyên môn',
          onPressed: _createPost,
          child: const Icon(Icons.edit_outlined),
        ),
      ),
    );
  }

  Widget _buildBody(ForumState state) {
    if (state.isLoading && state.posts == null) {
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 4,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const SkeletonWidget(
                      width: 40,
                      height: 40,
                      borderRadius: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          SkeletonWidget(width: 120, height: 14),
                          SizedBox(height: 6),
                          SkeletonWidget(width: 80, height: 10),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const SkeletonWidget(width: double.infinity, height: 16),
                const SizedBox(height: 8),
                const SkeletonWidget(width: 200, height: 16),
                const SizedBox(height: 16),
                const SkeletonWidget(width: 80, height: 12),
              ],
            ),
          ),
        ),
      );
    }

    if (state.error != null && state.posts == null) {
      return ErrorStateWidget(message: state.error!, onRetry: _onRefresh);
    }

    if (state.posts == null || state.posts!.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.forum_outlined,
        title: 'Chưa có bài viết nào',
        message:
            'Chưa có câu hỏi hoặc thảo luận nào phù hợp với bộ lọc hiện tại.',
        buttonText: 'Tải lại',
        onButtonPressed: _onRefresh,
      );
    }

    final posts = state.posts!;
    if (posts.isEmpty)
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          Padding(
            padding: EdgeInsets.all(32),
            child: Text(
              'Không tìm thấy bài viết phù hợp.',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      );
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 100),
      itemCount: posts.length + 1,
      itemBuilder: (context, index) {
        if (index == posts.length)
          return Column(
            children: [
              if (state.error != null)
                Text(
                  state.error!,
                  style: const TextStyle(color: AppColors.error),
                ),
              if (state.hasMore)
                TextButton(
                  onPressed: state.isLoadingMore
                      ? null
                      : () => ref.read(forumProvider.notifier).loadMorePosts(),
                  child: Text(
                    state.isLoadingMore ? 'Đang tải...' : 'Xem thêm bài viết',
                  ),
                ),
            ],
          );
        final post = posts[index];

        return AppFadeSlide(
          key: ValueKey(post.postID),
          index: index,
          delayMs: 35,
          duration: const Duration(milliseconds: 260),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: ForumPostCard(
              post: post,
              onTap: () => context.push('/forum/${post.postID}'),
            ),
          ),
        );
      },
    );
  }
}
