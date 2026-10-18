import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/colors.dart';
import '../../../../core/widgets/app_back_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/skeleton_widget.dart';
import '../../../../core/network/community_api.dart';
import '../../../../core/widgets/community_polling.dart';
import '../../../../core/widgets/error_state_widget.dart';
import '../../domain/entities/forum_entities.dart';
import '../providers/forum_provider.dart';
import '../widgets/forum_comment_item.dart';
import '../widgets/forum_content_menu.dart';

class ForumDetailScreen extends ConsumerStatefulWidget {
  final String postID;
  const ForumDetailScreen({super.key, required this.postID});

  @override
  ConsumerState<ForumDetailScreen> createState() => _ForumDetailScreenState();
}

class _ForumDetailScreenState extends ConsumerState<ForumDetailScreen>
    with CommunityPolling<ForumDetailScreen> {
  final TextEditingController _replyController = TextEditingController();
  final FocusNode _replyFocusNode = FocusNode();
  Comment? _replyingToComment;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    startCommunityPolling();
  }

  @override
  void refreshCommunity() => ref
      .read(postDetailProvider(widget.postID).notifier)
      .loadDetails(silent: true);

  @override
  void dispose() {
    stopCommunityPolling();
    _replyController.dispose();
    _replyFocusNode.dispose();
    super.dispose();
  }

  void _onReplyToComment(Comment comment) {
    setState(() {
      _replyingToComment = comment;
    });
    _replyFocusNode.requestFocus();
  }

  void _cancelReply() {
    setState(() {
      _replyingToComment = null;
      _replyController.clear();
    });
    _replyFocusNode.unfocus();
  }

  Future<void> _submitReply() async {
    if (_isSubmitting || _replyController.text.trim().isEmpty) return;

    setState(() => _isSubmitting = true);
    final submitted = await ref
        .read(postDetailProvider(widget.postID).notifier)
        .submitComment(
          _replyController.text.trim(),
          parentCommentID: _replyingToComment?.commentID,
        );

    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      if (submitted) {
        _replyController.clear();
        _replyingToComment = null;
      }
    });
    if (submitted) _replyFocusNode.unfocus();
  }

  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút trước';
    if (diff.inHours < 24) return '${diff.inHours} giờ trước';
    if (diff.inDays == 1) return 'Hôm qua';
    return '${diff.inDays} ngày trước';
  }

  @override
  Widget build(BuildContext context) {
    final detailState = ref.watch(postDetailProvider(widget.postID));

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text('Chi tiết câu hỏi'),
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: AppColors.primary,
        actions: [
          if (detailState.post != null)
            ForumContentMenu(
              id: detailState.post!.postID,
              authorId: detailState.post!.authorUserID,
              content: detailState.post!.content,
              title: detailState.post!.title,
              onChanged: () {
                refreshCommunity();
                ref.read(forumProvider.notifier).loadPosts();
              },
            ),
          IconButton(
            tooltip: 'Tải lại',
            onPressed: refreshCommunity,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
        leading: const Padding(
          padding: EdgeInsets.only(left: 12),
          child: Center(
            child: AppBackButton(variant: AppBackButtonVariant.light),
          ),
        ),
      ),
      body: _buildBody(detailState),
      bottomNavigationBar: _buildBottomInputArea(),
    );
  }

  Widget _buildBody(PostDetailState state) {
    if (state.isLoading && state.post == null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            SkeletonWidget(width: 150, height: 16),
            SizedBox(height: 16),
            SkeletonWidget(width: double.infinity, height: 24),
            SizedBox(height: 16),
            SkeletonWidget(width: double.infinity, height: 16),
            SizedBox(height: 8),
            SkeletonWidget(width: double.infinity, height: 16),
            SizedBox(height: 8),
            SkeletonWidget(width: 200, height: 16),
          ],
        ),
      );
    }

    if (state.error != null && state.post == null) {
      return ErrorStateWidget(message: state.error!, onRetry: refreshCommunity);
    }

    final post = state.post;
    final comments = state.comments;

    if (post == null) return const SizedBox.shrink();

    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                state.error!,
                style: const TextStyle(color: AppColors.error),
              ),
            ),
          // Original Post Card
          AppCard(
            borderRadius: 24,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.primary.withValues(
                        alpha: 0.12,
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        color: AppColors.primary,
                      ),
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
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.5,
                                  ),
                                ),
                              ),
                              if (post.isAuthorVerified)
                                const Padding(
                                  padding: EdgeInsets.only(left: 4),
                                  child: Icon(
                                    Icons.verified_rounded,
                                    color: AppColors.primary,
                                    size: 15,
                                  ),
                                ),
                            ],
                          ),
                          Text(
                            _formatTime(post.createdAt),
                            style: const TextStyle(
                              color: AppColors.textHint,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.tertiary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          post.topicName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.tertiary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  post.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  post.content,
                  style: const TextStyle(
                    fontSize: 14.5,
                    height: 1.55,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (CommunityConfig.useApi)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: TextButton.icon(
                      onPressed: () => ref
                          .read(postDetailProvider(widget.postID).notifier)
                          .toggleLike(),
                      icon: Icon(
                        post.likedByMe ? Icons.favorite : Icons.favorite_border,
                      ),
                      label: Text('${post.likesCount} lượt thích'),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Comments Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Text(
              'Bình luận (${post.commentCount})',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 8),

          if (state.isLoading && comments == null)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SkeletonWidget(width: double.infinity, height: 50),
            )
          else if (comments != null && comments.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Center(
                child: Text(
                  'Chưa có bình luận nào.\nHãy là người đầu tiên trả lời!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          else if (comments != null)
            AppCard(
              borderRadius: 24,
              padding: const EdgeInsets.all(12),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: comments.length,
                separatorBuilder: (context, index) =>
                    const Divider(height: 1, color: AppColors.divider),
                itemBuilder: (context, index) {
                  return ForumCommentItem(
                    comment: comments[index],
                    onReply: _onReplyToComment,
                    onChanged: refreshCommunity,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomInputArea() {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_replyingToComment != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.reply_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Đang trả lời ${_replyingToComment!.authorName}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  GestureDetector(
                    onTap: _cancelReply,
                    child: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _replyController,
                  enabled: !_isSubmitting,
                  maxLength: 5000,
                  focusNode: _replyFocusNode,
                  maxLines: 3,
                  minLines: 1,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _submitReply(),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: 'Nhập câu trả lời chuyên môn...',
                    hintStyle: const TextStyle(
                      color: AppColors.textHint,
                      fontSize: 13.5,
                    ),
                    filled: true,
                    fillColor: AppColors.scaffoldBg,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _isSubmitting
                  ? const Padding(
                      padding: EdgeInsets.all(10),
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      ),
                    )
                  : MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x400058BC),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: _submitReply,
                        ),
                      ),
                    ),
            ],
          ),
        ],
      ),
    );
  }
}
