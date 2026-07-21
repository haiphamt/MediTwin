import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/shared_widgets/app_chip.dart';
import '../../../../core/shared_widgets/app_text_field.dart';
import '../../domain/models/medicine_model.dart';
import '../providers/add_medicine_form_provider.dart';

class ReminderSection extends ConsumerWidget {
  const ReminderSection({super.key});

  String _getMealTimingName(MealTiming timing) {
    switch (timing) {
      case MealTiming.before: return 'TrÆ°á»›c Äƒn';
      case MealTiming.after: return 'Sau Äƒn';
      case MealTiming.withMeal: return 'Trong bá»¯a Äƒn';
      case MealTiming.none: return 'KhÃ´ng quan trá»ng';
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Nháº¯c nhá»Ÿ uá»‘ng thuá»‘c', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            Switch(
              value: formState.remindersEnabled,
              onChanged: (val) {
                formNotifier.setRemindersEnabled(val);
              },
            ),
          ],
        ),
        
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: formState.remindersEnabled
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Text('Sá»‘ láº§n uá»‘ng má»—i ngÃ y', style: theme.textTheme.bodyMedium),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: theme.colorScheme.outlineVariant),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove, size: 20),
                                onPressed: formState.reminderCountPerDay > 1
                                    ? () => formNotifier.setReminderCount(formState.reminderCountPerDay - 1)
                                    : null,
                                color: theme.colorScheme.primary,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                              ),
                              SizedBox(
                                width: 24,
                                child: Text(
                                  formState.reminderCountPerDay.toString(),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add, size: 20),
                                onPressed: formState.reminderCountPerDay < 24
                                    ? () => formNotifier.setReminderCount(formState.reminderCountPerDay + 1)
                                    : null,
                                color: theme.colorScheme.primary,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text('CÃ¡c khung giá» (Cháº¡m Ä‘á»ƒ sá»­a)', style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: formState.reminderTimes.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final time = entry.value;
                        return ActionChip(
                          avatar: const Icon(Icons.access_time_rounded, size: 18),
                          label: Text('${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}'),
                          onPressed: () => _editReminderTime(context, ref, idx),
                          backgroundColor: theme.colorScheme.primaryContainer.withOpacity(0.5),
                          labelStyle: TextStyle(color: theme.colorScheme.onPrimaryContainer, fontWeight: FontWeight.bold),
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    
                    Text('DÃ¹ng thuá»‘c', style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: MealTiming.values.map((timing) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: AppFilterChip(
                              label: _getMealTimingName(timing),
                              isSelected: formState.mealTiming == timing,
                              onSelected: (selected) {
                                if (selected) formNotifier.setMealTiming(timing);
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    AppTextField(
                      controller: formNotifier.reminderNoteController,
                      label: 'Ghi chÃº nháº¯c nhá»Ÿ uá»‘ng thuá»‘c',
                      hintText: 'VÃ­ dá»¥: Uá»‘ng vá»›i nhiá»u nÆ°á»›c...',
                      maxLines: 3,
                      onChanged: (_) => formNotifier.notifyListeners(),
                    ),
                  ],
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
