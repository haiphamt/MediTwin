import 'package:flutter/material.dart';
import '../../../../app/theme/colors.dart';
import '../../../../shared/enums/verification_status.dart';

class VerificationStatusBadge extends StatelessWidget {
  final VerificationStatus status;
  
  const VerificationStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    String text;
    IconData icon;

    switch (status) {
      case VerificationStatus.approved:
        bgColor = AppColors.verifiedGreen.withValues(alpha: 0.12);
        textColor = AppColors.verifiedGreen;
        text = 'ĐÃ XÁC THỰC';
        icon = Icons.verified;
        break;
      case VerificationStatus.pending:
        bgColor = AppColors.pendingOrange.withValues(alpha: 0.12);
        textColor = AppColors.pendingOrange;
        text = 'ĐANG XÉT DUYỆT';
        icon = Icons.hourglass_empty;
        break;
      case VerificationStatus.rejected:
        bgColor = AppColors.rejectedRed.withValues(alpha: 0.12);
        textColor = AppColors.rejectedRed;
        text = 'BỊ TỪ CHỐI';
        icon = Icons.gpp_bad;
        break;
      case VerificationStatus.none:
        return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: textColor.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: textColor, size: 16),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
