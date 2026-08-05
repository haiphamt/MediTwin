import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class UserStatusBadge extends StatelessWidget {
  final String status;

  const UserStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color textColor;
    Color bgColor;
    Color borderColor;
    String label;
    IconData icon;

    if (status == 'active') {
      textColor = AppColors.success;
      bgColor = AppColors.successContainer;
      borderColor = AppColors.success.withValues(alpha: 0.2);
      label = 'Đang hoạt động';
      icon = Icons.check_circle;
    } else {
      textColor = AppColors.error;
      bgColor = AppColors.errorContainer;
      borderColor = AppColors.error.withValues(alpha: 0.2);
      label = 'Đã khóa';
      icon = Icons.cancel;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
