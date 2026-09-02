import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/shared_widgets/app_text_field.dart';
import '../../../../core/shared_widgets/app_quantity_stepper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/models/medicine_model.dart';
import '../providers/add_medicine_form_provider.dart';

class ReminderSection extends ConsumerWidget {
  const ReminderSection({super.key});

  String _getMealTimingName(BuildContext context, MealTiming timing) {
    final l10n = AppLocalizations.of(context);
    switch (timing) {
      case MealTiming.before:
        return l10n?.mealTimingBefore ?? 'Trước ăn';
      case MealTiming.after:
        return l10n?.mealTimingAfter ?? 'Sau ăn';
      case MealTiming.withMeal:
        return l10n?.mealTimingWithMeal ?? 'Trong bữa ăn';
      case MealTiming.none:
        return l10n?.mealTimingNone ?? 'Không quan trọng';
    }
  }

  IconData _getMealTimingIcon(MealTiming timing) {
    switch (timing) {
      case MealTiming.before:
        return Icons.alarm_rounded;
      case MealTiming.after:
        return Icons.done_all_rounded;
      case MealTiming.withMeal:
        return Icons.flatware_rounded;
      case MealTiming.none:
        return Icons.restaurant_menu_rounded;
    }
  }

  Future<void> _editReminderTime(
    BuildContext context,
    WidgetRef ref,
    int index,
  ) async {
    final state = ref.read(addMedicineFormProvider);
    final time = await showTimePicker(
      context: context,
      initialTime: state.reminderTimes[index],
      initialEntryMode: TimePickerEntryMode.input,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (time != null) {
      ref
          .read(addMedicineFormProvider.notifier)
          .updateReminderTime(index, time);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final formState = ref.watch(addMedicineFormProvider);
    final formNotifier = ref.read(addMedicineFormProvider.notifier);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Switch Header Card ──
          InkWell(
            onTap: () =>
                formNotifier.setRemindersEnabled(!formState.remindersEnabled),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: formState.remindersEnabled
                          ? AppColors.primary.withValues(alpha: 0.12)
                          : AppColors.offlineIndicator.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.alarm_on_rounded,
                      color: formState.remindersEnabled
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n?.reminders ?? 'Nhắc nhở uống thuốc',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          formState.remindersEnabled
                              ? (l10n?.remindersEnabled ??
                                    'Đang bật lịch nhắc nhở')
                              : (l10n?.remindersDisabled ??
                                    'Bật để nhận thông báo uống thuốc'),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: formState.remindersEnabled,
                    activeColor: AppColors.primary,
                    activeTrackColor: AppColors.primary.withValues(alpha: 0.3),
                    onChanged: (val) {
                      formNotifier.setRemindersEnabled(val);
                    },
                  ),
                ],
              ),
            ),
          ),

          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Container(
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.border, width: 1),
                ),
              ),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Stepper row ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n?.timesPerDay ?? 'Số lần uống mỗi ngày',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n?.timesPerDaySubtitle ??
                                  'Số cữ thuốc trong một ngày',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // ── Unified Pill Stepper ──
                      AppQuantityStepper(
                        value: formState.reminderCountPerDay,
                        min: 1,
                        max: 24,
                        onChanged: (val) => formNotifier.setReminderCount(val),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ── Time selection list ──
                  Text(
                    l10n?.tapToEditTime ?? 'Các khung giờ (Chạm để sửa)',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: formState.reminderTimes.asMap().entries.map((
                      entry,
                    ) {
                      final idx = entry.key;
                      final time = entry.value;
                      final timeStr =
                          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
                      return InkWell(
                        onTap: () => _editReminderTime(context, ref, idx),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.access_time_rounded,
                                size: 14,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                timeStr,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // ── Meal Timings selection ──
                  Text(
                    l10n?.mealRelation ?? 'Dùng thuốc',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: MealTiming.values.map((timing) {
                        final isSelected = formState.mealTiming == timing;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: InkWell(
                            onTap: () => formNotifier.setMealTiming(timing),
                            borderRadius: BorderRadius.circular(24),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primary
                                    : theme.colorScheme.onSurface.withValues(
                                        alpha: 0.04,
                                      ),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : Colors.transparent,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _getMealTimingIcon(timing),
                                    size: 15,
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _getMealTimingName(context, timing),
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: isSelected
                                              ? Colors.white
                                              : AppColors.textPrimary,
                                          fontWeight: isSelected
                                              ? FontWeight.w600
                                              : FontWeight.normal,
                                        ),
                                  ),
                                  if (isSelected) ...[
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.check_rounded,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Notes text area ──
                  AppTextField(
                    controller: formNotifier.reminderNoteController,
                    label: l10n?.notes ?? 'Ghi chú nhắc nhở uống thuốc',
                    hintText: 'Lời dặn, nhắc nhở uống thuốc...',
                    isExpandable: true,
                    minHeight: 76,
                    maxHeight: 140,
                    onChanged: (_) => formNotifier.notifyListeners(),
                  ),
                ],
              ),
            ),
            crossFadeState: formState.remindersEnabled
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 250),
          ),
        ],
      ),
    );
  }
}
