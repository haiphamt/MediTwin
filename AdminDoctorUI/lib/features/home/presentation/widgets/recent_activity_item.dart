import 'package:flutter/material.dart';
import '../../../../app/theme/colors.dart';
import '../../domain/entities/dashboard_data.dart';

class RecentActivityItemWidget extends StatelessWidget {
  final RecentActivity activity;
  final VoidCallback? onTap;

  const RecentActivityItemWidget({
    super.key,
    required this.activity,
    this.onTap,
  });

  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút trước';
    if (diff.inHours < 24) return '${diff.inHours} giờ trước';
    if (diff.inDays == 1) return 'Hôm qua';
    return '${diff.inDays} ngày trước';
  }

  IconData _getIcon() {
    switch (activity.type) {
      case ActivityType.forum:
        return Icons.forum_outlined;
      case ActivityType.chat:
        return Icons.chat_bubble_outline;
      case ActivityType.access:
        return Icons.vpn_key_outlined;
    }
  }

  Color _getColor() {
    switch (activity.type) {
      case ActivityType.forum:
        return AppColors.tertiary;
      case ActivityType.chat:
        return AppColors.secondary;
      case ActivityType.access:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor();
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24), // matching AppCard border radius
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(_getIcon(), color: color, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    activity.description,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatTime(activity.timestamp),
                    style: const TextStyle(
                      color: AppColors.textHint,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
