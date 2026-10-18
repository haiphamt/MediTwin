import 'package:flutter/material.dart';
import 'forum_content_menu.dart';
import '../../../../app/theme/colors.dart';
import '../../domain/entities/forum_entities.dart';

class ForumCommentItem extends StatefulWidget {
  final Comment comment;
  final int depth; // up to 3 for max nesting
  final Function(Comment) onReply;
  final VoidCallback? onChanged;

  const ForumCommentItem({
    super.key,
    required this.comment,
    this.depth = 0,
    required this.onReply,
    this.onChanged,
  });

  @override
  State<ForumCommentItem> createState() => _ForumCommentItemState();
}

class _ForumCommentItemState extends State<ForumCommentItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _highlightController;
  late Animation<Color?> _highlightColor;

  @override
  void initState() {
    super.initState();
    _highlightController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _highlightColor = ColorTween(
      begin: AppColors.primary.withValues(alpha: 0.1),
      end: Colors.transparent,
    ).animate(_highlightController);

    // If this is a very newly created comment (e.g. less than 2s ago), highlight it
    if (DateTime.now().difference(widget.comment.createdAt).inSeconds < 2) {
      _highlightController.forward();
    } else {
      _highlightController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _highlightController.dispose();
    super.dispose();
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
    final visualDepth = widget.depth > 2 ? 2 : widget.depth;
    final paddingLeft = visualDepth * 24.0;
    final isDoctor = widget.comment.authorRole == 'doctor';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedBuilder(
          animation: _highlightColor,
          builder: (context, child) {
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                color: isDoctor
                    ? AppColors.primary.withValues(alpha: 0.04)
                    : _highlightColor.value,
                borderRadius: BorderRadius.circular(14),
                border: isDoctor
                    ? Border.all(
                        color: AppColors.primary.withValues(alpha: 0.15),
                      )
                    : null,
              ),
              padding: EdgeInsets.only(
                left: paddingLeft + 12,
                top: 12,
                bottom: 12,
                right: 14,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: isDoctor
                        ? AppColors.primary.withValues(alpha: 0.12)
                        : Colors.grey.shade200,
                    child: Icon(
                      isDoctor ? Icons.local_hospital : Icons.person,
                      color: isDoctor
                          ? AppColors.primary
                          : Colors.grey.shade600,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          widget.comment.authorName,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                            color: isDoctor
                                                ? AppColors.primary
                                                : AppColors.textPrimary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (widget.comment.isAuthorVerified) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary.withValues(
                                              alpha: 0.1,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.verified,
                                                color: AppColors.primary,
                                                size: 12,
                                              ),
                                              SizedBox(width: 2),
                                              Text(
                                                'Bác sĩ',
                                                style: TextStyle(
                                                  color: AppColors.primary,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  if (widget.comment.isAcceptedAnswer) ...[
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.verifiedGreen
                                            .withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: AppColors.verifiedGreen
                                              .withValues(alpha: 0.4),
                                        ),
                                      ),
                                      child: const Text(
                                        '✔ Câu trả lời hay nhất',
                                        style: TextStyle(
                                          color: AppColors.verifiedGreen,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (!widget.comment.isAcceptedAnswer)
                              Text(
                                _formatTime(widget.comment.createdAt),
                                style: const TextStyle(
                                  color: AppColors.textHint,
                                  fontSize: 11,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ForumContentMenu(
                              id: widget.comment.commentID,
                              authorId: widget.comment.authorUserID,
                              content: widget.comment.content,
                              onChanged: widget.onChanged ?? () {},
                            ),
                          ],
                        ),
                        Text(
                          widget.comment.content,
                          style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.4,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => widget.onReply(widget.comment),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.reply,
                                size: 14,
                                color: AppColors.primary,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Trả lời',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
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
          },
        ),

        // Recursive children rendering
        if (widget.comment.replies.isNotEmpty)
          ...widget.comment.replies.map(
            (reply) => ForumCommentItem(
              comment: reply,
              depth: widget.depth + 1,
              onReply: widget.onReply,
              onChanged: widget.onChanged,
            ),
          ),
      ],
    );
  }
}
