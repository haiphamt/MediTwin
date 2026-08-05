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
        textColor = const Color(0xFFD97706);
        bgColor = const Color(0xFFFFFBEB);
        borderColor = const Color(0xFFFDE68A);
        label = 'Chờ duyệt';
        break;
      case 'verified':
      case 'approved':
        textColor = const Color(0xFF059669);
        bgColor = const Color(0xFFECFDF5);
        borderColor = const Color(0xFFA7F3D0);
        label = 'Đã duyệt';
        break;
      case 'rejected':
        textColor = AppColors.error;
        bgColor = AppColors.errorContainer;
        borderColor = const Color(0xFFFECDD3);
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
        borderRadius: BorderRadius.circular(12),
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
