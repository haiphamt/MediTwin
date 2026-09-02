import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/colors.dart';

import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/skeleton_widget.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../../../core/widgets/app_fade_slide.dart';
import '../providers/forum_provider.dart';
import '../widgets/forum_filter_chips.dart';
import '../widgets/forum_post_card.dart';

class ForumScreen extends ConsumerStatefulWidget {
  const ForumScreen({super.key});

  @override
  ConsumerState<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends ConsumerState<ForumScreen> {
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
            title: 'Diễn đàn',
            subtitle: 'Kết nối và thảo luận chuyên môn',
            variant: AppHeaderVariant.simple,
            showProfileIcon: false,
            showSearch: true,
            searchHint: 'Tìm kiếm câu hỏi, chuyên khoa...',
            unreadNotifications: 1, // mock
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

    if (state.error != null) {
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

    return ListView.builder(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 100),
      itemCount: state.posts!.length,
      itemBuilder: (context, index) {
        final post = state.posts![index];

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
