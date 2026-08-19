import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/reminder_model.dart';
import '../providers/home_provider.dart';

enum TimeOfDaySession {
  morning('Buổi sáng', '☕', 6, 10),
  noon('Buổi trưa', '☀️', 11, 13),
  afternoon('Buổi chiều', '🌤', 14, 17),
  evening('Buổi tối', '🌙', 18, 23);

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
      return const Center(child: Text('Không có lịch uống thuốc nào hôm nay.'));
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
                Flexible(
                  child: Text(
                    session.label,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 6.0),
              child: _TimelineItemCard(reminder: reminder),
            );
          }),
        ],
      ),
    );
  }
}

class _TimelineItemCard extends ConsumerStatefulWidget {
  final ReminderModel reminder;
  const _TimelineItemCard({required this.reminder});

  @override
  ConsumerState<_TimelineItemCard> createState() => _TimelineItemCardState();
}

class _TimelineItemCardState extends ConsumerState<_TimelineItemCard> {
  bool _isExpanded = false;

  void _toggleExpand() {
    if (widget.reminder.isPrescription) {
      setState(() {
        _isExpanded = !_isExpanded;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final reminder = widget.reminder;
    final timeStr = '${reminder.time.hour.toString().padLeft(2, '0')}:${reminder.time.minute.toString().padLeft(2, '0')}';

    return GestureDetector(
      onTap: _toggleExpand,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border.withAlpha(150), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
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
                    reminder.isPrescription ? Icons.receipt_long_rounded : Icons.medication_rounded,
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
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              reminder.medicineName,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.textPrimary,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (reminder.isPrescription) ...[
                            const SizedBox(width: 4),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: AnimatedRotation(
                                  turns: _isExpanded ? 0.5 : 0.0,
                                  duration: const Duration(milliseconds: 300),
                                  child: Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: AppColors.textSecondary,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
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
                  mainAxisSize: MainAxisSize.min,
                  children: [
                      Text(
                        timeStr,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      if (reminder.isTaken)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.check_rounded, size: 14, color: AppColors.success),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'Đã uống',
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        SizedBox(
                          height: 36,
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
                            child: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Uống ngay', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
            if (reminder.isPrescription && reminder.subMedicines != null)
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                alignment: Alignment.topCenter,
                curve: Curves.fastOutSlowIn,
                child: _isExpanded
                    ? Container(
                        margin: const EdgeInsets.only(top: 16),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: reminder.subMedicines!.map((sub) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: reminder.isTaken ? AppColors.success : AppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      sub['name'] ?? '',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    sub['dosage'] ?? '',
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
          ],
        ),
      ),
    );
  }
}
