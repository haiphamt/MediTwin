import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class DoctorStatusBadge extends StatelessWidget {
  final String status;

  const DoctorStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color textColor;
    Color bgColor;
    Color borderColor;
    String label;

    switch (status.toLowerCase()) {
      case 'pending':
        textColor = AppColors.pastelAmberText;
        bgColor = AppColors.pastelAmberBg;
        borderColor = AppColors.pastelAmberBorder;
        label = 'Chờ duyệt';
        break;
      case 'verified':
      case 'approved':
        textColor = AppColors.pastelGreenText;
        bgColor = AppColors.pastelGreenBg;
        borderColor = AppColors.pastelGreenBorder;
        label = 'Đã duyệt';
        break;
      case 'rejected':
        textColor = AppColors.pastelRoseText;
        bgColor = AppColors.pastelRoseBg;
        borderColor = AppColors.pastelRoseBorder;
        label = 'Từ chối';
        break;
      default:
        textColor = AppColors.outline;
        bgColor = AppColors.surfaceContainer;
        borderColor = AppColors.outlineVariant;
        label = 'Không xác định';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
