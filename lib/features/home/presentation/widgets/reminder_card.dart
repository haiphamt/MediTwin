import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/reminder_model.dart';

class ReminderCard extends StatelessWidget {
  final ReminderModel reminder;
  final VoidCallback onTaken;

  const ReminderCard({
    super.key,
    required this.reminder,
    required this.onTaken,
  });

  @override
  Widget build(BuildContext context) {
    final timeStr = '${reminder.time.hour.toString().padLeft(2, '0')}:${reminder.time.minute.toString().padLeft(2, '0')}';
    
    return GestureDetector(
      onTap: reminder.isTaken ? null : onTaken,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withAlpha(5),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Medicine Icon
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: reminder.isTaken ? AppColors.success.withAlpha(20) : AppColors.primary.withAlpha(15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.medication_rounded,
                color: reminder.isTaken ? AppColors.success : AppColors.primary,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            // Middle section (Name, dosage, and Status chip)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reminder.medicineName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: reminder.isTaken ? AppColors.textSecondary : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    reminder.dosage,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),

                ],
              ),
            ),
            // Right section (Time badge on top-right and Checkmark below if not taken)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    timeStr,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: reminder.isTaken ? AppColors.textSecondary : AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (!reminder.isTaken) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Uá»‘ng ngay',
                      style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.success.withAlpha(20),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.check, color: AppColors.success, size: 16),
                        SizedBox(width: 4),
                        Text(
                          'ÄÃ£ uá»‘ng',
                          style: TextStyle(fontSize: 13, color: AppColors.success, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

