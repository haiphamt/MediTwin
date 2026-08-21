import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/shared_widgets/app_text_field.dart';
import '../../domain/models/medicine_model.dart';
import '../providers/add_medicine_form_provider.dart';

class ReminderSection extends ConsumerWidget {
  const ReminderSection({super.key});

  String _getMealTimingName(MealTiming timing) {
    switch (timing) {
      case MealTiming.before: return 'Trước ăn';
      case MealTiming.after: return 'Sau ăn';
      case MealTiming.withMeal: return 'Trong bữa ăn';
      case MealTiming.none: return 'Không quan trọng';
    }
  }

  IconData _getMealTimingIcon(MealTiming timing) {
    switch (timing) {
      case MealTiming.before: return Icons.alarm_rounded;
      case MealTiming.after: return Icons.done_all_rounded;
      case MealTiming.withMeal: return Icons.flatware_rounded;
      case MealTiming.none: return Icons.restaurant_menu_rounded;
    }
  }

  Future<void> _editReminderTime(BuildContext context, WidgetRef ref, int index) async {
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
      ref.read(addMedicineFormProvider.notifier).updateReminderTime(index, time);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final formState = ref.watch(addMedicineFormProvider);
    final formNotifier = ref.read(addMedicineFormProvider.notifier);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.015),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Switch Header Card ──
          InkWell(
            onTap: () => formNotifier.setRemindersEnabled(!formState.remindersEnabled),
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
                      color: formState.remindersEnabled ? AppColors.primary : AppColors.textSecondary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Nhắc nhở uống thuốc',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          formState.remindersEnabled ? 'Đang bật lịch nhắc nhở' : 'Bật để nhận thông báo uống thuốc',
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
                    activeThumbColor: AppColors.primary,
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
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.border.withValues(alpha: 0.6)),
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Số lần uống mỗi ngày',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Số cữ thuốc trong một ngày',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      // ── Minimal flat stepper ──
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: formState.reminderCountPerDay > 1
                                ? () => formNotifier.setReminderCount(formState.reminderCountPerDay - 1)
                                : null,
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: formState.reminderCountPerDay > 1
                                      ? AppColors.border
                                      : AppColors.border.withValues(alpha: 0.4),
                                  width: 1.2,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.remove_rounded,
                                size: 15,
                                color: formState.reminderCountPerDay > 1
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary.withValues(alpha: 0.3),
                              ),
                            ),
                          ),
                          Container(
                            constraints: const BoxConstraints(minWidth: 38),
                            alignment: Alignment.center,
                            child: Text(
                              formState.reminderCountPerDay.toString(),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: formState.reminderCountPerDay < 24
                                ? () => formNotifier.setReminderCount(formState.reminderCountPerDay + 1)
                                : null,
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.add_rounded,
                                size: 15,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  
                  // ── Time selection list ──
                  Text(
                    'Các khung giờ (Chạm để sửa)',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: formState.reminderTimes.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final time = entry.value;
                      final timeStr = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
                      return InkWell(
                        onTap: () => _editReminderTime(context, ref, idx),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.access_time_rounded, size: 13, color: AppColors.primary),
                              const SizedBox(width: 4),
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
                    'Dùng thuốc',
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
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                              decoration: BoxDecoration(
                                color: isSelected 
                                    ? AppColors.primary 
                                    : theme.colorScheme.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected 
                                      ? AppColors.primary 
                                      : theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _getMealTimingIcon(timing), 
                                    size: 13, 
                                    color: isSelected ? Colors.white : AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _getMealTimingName(timing),
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: isSelected ? Colors.white : AppColors.textPrimary,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                  if (isSelected) ...[
                                    const SizedBox(width: 4),
                                    const Icon(Icons.check_rounded, size: 12, color: Colors.white),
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
                    label: 'Ghi chú nhắc nhở uống thuốc',
                    floatingLabel: true,
                    hintText: 'Ví dụ: Uống với nhiều nước...',
                    maxLines: 3,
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
