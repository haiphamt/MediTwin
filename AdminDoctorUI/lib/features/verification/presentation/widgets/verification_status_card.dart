import 'package:flutter/material.dart';
import '../../../../app/theme/colors.dart';
import '../../../../core/widgets/app_card.dart';

class VerificationStatusCard extends StatelessWidget {
  final String status;
  final String? reason;

  const VerificationStatusCard({super.key, required this.status, this.reason});

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData icon;
    String label;
    String description;

    switch (status) {
      case 'approved':
        color = AppColors.verifiedGreen;
        icon = Icons.verified_user_rounded;
        label = 'Tài khoản đã xác thực';
        description =
            'Bạn có đầy đủ quyền trả lời diễn đàn và tư vấn cho bệnh nhân.';
        break;
      case 'rejected':
        color = AppColors.rejectedRed;
        icon = Icons.gpp_bad_rounded;
        label = 'Hồ sơ bị từ chối';
        description =
            reason ??
            'Vui lòng kiểm tra và cập nhật lại bằng cấp/chứng chỉ hành nghề.';
        break;
      case 'pending':
        color = AppColors.pendingOrange;
        icon = Icons.hourglass_top_rounded;
        label = 'Đang chờ xét duyệt';
        description =
            'Ban quản trị MediTwin đang kiểm tra thông tin hành nghề của bạn.';
        break;
      default:
        color = AppColors.textSecondary;
        icon = Icons.badge_outlined;
        label = 'Chưa nộp hồ sơ';
        description =
            'Vui lòng điền thông tin và gửi hình ảnh chứng chỉ hành nghề.';
    }

    return AppCard(
      backgroundColor: color.withValues(alpha: 0.06),
      border: Border.all(color: color.withValues(alpha: 0.35), width: 1.5),
      padding: const EdgeInsets.all(20),
      borderRadius: 24,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
