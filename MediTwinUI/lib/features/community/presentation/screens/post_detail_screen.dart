import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:math' as math;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/shared_widgets/app_text_field.dart';
import '../providers/community_provider.dart';
import '../../domain/models/community_post_model.dart';
import '../../../../l10n/app_localizations.dart';

class PostDetailScreen extends ConsumerStatefulWidget {
  final String postId;
  const PostDetailScreen({super.key, required this.postId});

  @override
  ConsumerState<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends ConsumerState<PostDetailScreen> {
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _addComment() {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    ref.read(communityPostsProvider.notifier).addComment(widget.postId, text);
    _commentController.clear();
    FocusScope.of(context).unfocus();
  }

  void _showPostOptions(CommunityPost post) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.copy_rounded),
                title: Text(
                  l10n?.communityCopyPostLink ?? 'Sao chép liên kết bài viết',
                ),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        l10n?.communityPostLinkCopied ??
                            'Đã sao chép liên kết vào bộ nhớ tạm',
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.report_gmailerrorred_rounded,
                  color: Colors.red,
                ),
                title: Text(
                  l10n?.communityReportPost ?? 'Báo cáo vi phạm',
                  style: const TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        l10n?.communityReportThanks ??
                            'Cảm ơn bạn đã báo cáo. Chúng tôi sẽ xem xét bài viết này.',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final postsAsync = ref.watch(communityPostsProvider);
    final l10n = AppLocalizations.of(context);
    final isEn = Localizations.localeOf(context).languageCode == 'en';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n?.communityPostsTab ?? (isEn ? 'Posts' : 'Bài viết'),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: postsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text(isEn ? 'Error loading post' : 'Lỗi tải bài viết'),
        ),
        data: (posts) {
          final post = posts.firstWhere(
            (p) => p.id == widget.postId,
            orElse: () => CommunityPost(
              id: '',
              authorName: isEn ? 'Unknown' : 'Không xác định',
              authorRole: '',
              time: '',
              tag: '',
              title: isEn ? 'Post not found' : 'Bài viết không tìm thấy',
              content: isEn
                  ? 'The content of this post was deleted or is unavailable.'
                  : 'Nội dung bài viết đã bị xóa hoặc không khả dụng.',
              likes: 0,
              comments: [],
            ),
          );

          if (post.id.isEmpty) {
            return Center(
              child: Text(
                isEn
                    ? 'Post does not exist or has been deleted.'
                    : 'Bài viết không tồn tại hoặc đã bị xóa.',
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPostContent(context, post),
                      const SizedBox(height: 16),
                      const Divider(color: AppColors.border),
                      const SizedBox(height: 16),
                      _buildCommentsSection(context, post),
                    ],
                  ),
                ),
              ),
              _buildCommentInput(context),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPostContent(BuildContext context, CommunityPost post) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final isDoctor =
        post.authorRole.contains('Bác sĩ') ||
        post.authorRole.toLowerCase().contains('doctor');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              backgroundColor: theme.colorScheme.primaryContainer,
              child: const Icon(Icons.person, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          post.authorName,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isDoctor) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.verified,
                          color: AppColors.primary,
                          size: 14,
                        ),
                      ],
                    ],
                  ),
                  Text(
                    post.time,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.more_horiz),
              onPressed: () => _showPostOptions(post),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(spacing: 8, children: [_buildTag(context, post.tag)]),
        const SizedBox(height: 12),
        Text(
          post.title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          post.content,
          style: theme.textTheme.bodyLarge?.copyWith(
            height: 1.5,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _buildInteractionButton(
                context,
                post.isLiked ? Icons.thumb_up_rounded : Icons.thumb_up_outlined,
                isEn ? '${post.likes} Like' : '${post.likes} Thích',
                isActive: post.isLiked,
                onTap: () {
                  ref.read(communityPostsProvider.notifier).toggleLike(post.id);
                },
              ),
            ),
            Expanded(
              child: _buildInteractionButton(
                context,
                Icons.chat_bubble_outline_rounded,
                isEn
                    ? '${post.comments.length} Comments'
                    : '${post.comments.length} Bình luận',
                onTap: () {},
              ),
            ),
            Expanded(
              child: _buildInteractionButton(
                context,
                Icons.share_rounded,
                isEn ? 'Share' : 'Chia sẻ',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        l10n?.communityPostLinkCopied ??
                            (isEn
                                ? 'Post link copied to clipboard!'
                                : 'Liên kết bài viết đã được sao chép!'),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCommentsSection(BuildContext context, CommunityPost post) {
    final theme = Theme.of(context);
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isEn
              ? 'Comments (${post.comments.length})'
              : 'Bình luận (${post.comments.length})',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ...post.comments.map((comment) => _buildCommentItem(context, comment)),
      ],
    );
  }

  Widget _buildCommentItem(BuildContext context, String commentContent) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    String name = isEn ? 'Member' : 'Thành viên';
    String text = commentContent;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 18,
            child: Icon(Icons.person, size: 20, color: AppColors.textSecondary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border.withAlpha(100)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(text, style: const TextStyle(height: 1.4)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Row(
                    children: [
                      Text(
                        isEn ? 'Just now' : 'Vừa xong',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        isEn ? 'Like' : 'Thích',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        isEn ? 'Reply' : 'Phản hồi',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentInput(BuildContext context) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)
          .copyWith(
            bottom:
                12 + math.max(0.0, MediaQuery.of(context).viewInsets.bottom),
          ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.primary,
              child: Icon(Icons.person, color: AppColors.onPrimary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppTextField(
                controller: _commentController,
                isExpandable: true,
                minHeight: 44,
                maxHeight: 120,
                borderRadius: 24,
                fillColor: AppColors.surface,
                borderColor: AppColors.border,
                hintText: isEn ? 'Write a comment...' : 'Viết bình luận...',
                hintStyle: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.send_rounded, color: AppColors.primary),
              onPressed: _addComment,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(BuildContext context, String text) {
    final l10n = AppLocalizations.of(context);
    String display = text;
    if (text == 'Thảo luận' || text == 'Discussion') {
      display = l10n?.communityDiscussionTab ?? text;
    } else if (text == 'Chia sẻ kinh nghiệm' || text == 'Experience') {
      display = l10n?.communityExperienceTab ?? text;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        display,
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildInteractionButton(
    BuildContext context,
    IconData icon,
    String label, {
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    final color = isActive ? AppColors.primary : AppColors.textSecondary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: color),
            if (label.isNotEmpty) ...[
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
