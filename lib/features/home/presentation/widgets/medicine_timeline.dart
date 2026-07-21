import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/reminder_model.dart';
import '../providers/home_provider.dart';

enum TimeOfDaySession {
  morning('Buá»•i sÃ¡ng', 'â˜•', 6, 10),
  noon('Buá»•i trÆ°a', 'â˜€ï¸', 11, 13),
  afternoon('Buá»•i chiá»u', 'ðŸŒ¤', 14, 17),
  evening('Buá»•i tá»‘i', 'ðŸŒ™', 18, 23);

  final String label;
  final String icon;
  final int startHour;
  final int endHour;

  const TimeOfDaySession(this.label, this.icon, this.startHour, this.endHour);

  static TimeOfDaySession fromTime(DateTime time) {
    final h = time.hour;
    if (h >= 6 && h < 11) return morning;
    if (h >= 11 && h < 14) return noon;
    if (h >= 14 && h < 18) return afternoon;
    return evening;
  }
}

class MedicineTimeline extends ConsumerWidget {
  final List<ReminderModel> reminders;

  const MedicineTimeline({super.key, required this.reminders});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Group and sort
    final Map<TimeOfDaySession, List<ReminderModel>> grouped = {
      for (var session in TimeOfDaySession.values) session: []
    };

    for (var reminder in reminders) {
      grouped[TimeOfDaySession.fromTime(reminder.time)]!.add(reminder);
    }

    for (var list in grouped.values) {
      list.sort((a, b) => a.time.compareTo(b.time));
    }

    final activeSessions = TimeOfDaySession.values.where((s) => grouped[s]!.isNotEmpty).toList();

    if (activeSessions.isEmpty) {
      return const Center(child: Text('KhÃ´ng cÃ³ lá»‹ch uá»‘ng thuá»‘c nÃ o hÃ´m nay.'));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: activeSessions.map((session) {
        final sessionReminders = grouped[session]!;
        return _buildSessionSection(context, ref, session, sessionReminders);
      }).toList(),
    );
  }

  Widget _buildSessionSection(BuildContext context, WidgetRef ref, TimeOfDaySession session, List<ReminderModel> sessionReminders) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Row(
              children: [
                Text(
                  session.icon,
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(width: 8),
                Text(
                  session.label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    height: 1,
                    color: AppColors.border,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Medicine Cards
          ...sessionReminders.map((reminder) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
              child: _buildTimelineItem(context, ref, reminder),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(BuildContext context, WidgetRef ref, ReminderModel reminder) {
    final timeStr = '${reminder.time.hour.toString().padLeft(2, '0')}:${reminder.time.minute.toString().padLeft(2, '0')}';
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icon
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: reminder.isTaken ? AppColors.success.withAlpha(20) : AppColors.primary.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.medication_rounded,
              color: reminder.isTaken ? AppColors.success : AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  reminder.medicineName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  reminder.dosage,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Time and Action
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                timeStr,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              if (reminder.isTaken)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.success.withAlpha(20),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_rounded, size: 14, color: AppColors.success),
                      const SizedBox(width: 4),
                      Text(
                        'ÄÃ£ uá»‘ng',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                )
              else
                SizedBox(
                  height: 32,
                  child: ElevatedButton(
                    onPressed: () {
                      ref.read(homeRemindersProvider.notifier).markAsTaken(reminder.id);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text('Uá»‘ng ngay', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
