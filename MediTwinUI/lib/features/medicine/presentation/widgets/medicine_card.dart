import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:meditwin/core/theme/app_colors.dart';
import 'package:meditwin/core/shared_widgets/app_quantity_stepper.dart';
import 'package:meditwin/l10n/app_localizations.dart';
import '../../domain/models/medicine_model.dart';
import '../providers/medicine_list_provider.dart';

class MedicineCard extends ConsumerWidget {
  final MedicineModel medicine;
  final VoidCallback onTap;
  final bool isReadOnly;

  const MedicineCard({
    super.key,
    required this.medicine,
    required this.onTap,
    this.isReadOnly = false,
  });

  String _formatFrequency(BuildContext context, String? freq) {
    if (freq == null || freq.trim().isEmpty) return '';
    final isNumeric = double.tryParse(freq.trim()) != null;
    if (isNumeric) {
      return '$freq lần/ngày';
    }
    return freq.trim();
  }

  String _formatMealTiming(BuildContext context, MealTiming? timing) {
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
      default:
        return '';
    }
  }

  IconData _getIconForShape(MedicineShape? shape) {
    switch (shape) {
      case MedicineShape.pill:
        return Icons.medication_rounded;
      case MedicineShape.capsule:
        return Icons.medication_liquid_rounded;
      case MedicineShape.liquid:
        return Icons.local_drink_rounded;
      default:
        return Icons.medication_rounded;
    }
  }

  void _showQuickEditQuantityDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final oldQty = medicine.quantity ?? 0;
    final controller = TextEditingController(text: '$oldQty');
    controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: controller.text.length,
    );
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final currentInput = int.tryParse(controller.text) ?? oldQty;
            final delta = currentInput - oldQty;

            return AlertDialog(
              backgroundColor: theme.colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
              contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.inventory_2_rounded,
                      color: AppColors.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n?.editStock ?? 'Cập nhật tồn kho',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        medicine.name,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Tồn kho hiện tại: $oldQty ${medicine.unit ?? "viên"}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: controller,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        autofocus: true,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor: AppColors.surface,
                        ),
                        onChanged: (_) {
                          setDialogState(() {});
                        },
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return l10n?.valRequired ?? 'Vui lòng nhập số lượng';
                          }
                          final n = int.tryParse(val);
                          if (n == null || n < 0) {
                            return l10n?.valPositiveNumberNotNum ??
                                'Số lượng không hợp lệ';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      // Realtime Delta Calculation Display
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: delta > 0
                              ? AppColors.success.withValues(alpha: 0.1)
                              : delta < 0
                                  ? AppColors.warning.withValues(alpha: 0.1)
                                  : Colors.grey.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              delta > 0
                                  ? Icons.add_circle_outline_rounded
                                  : delta < 0
                                      ? Icons.remove_circle_outline_rounded
                                      : Icons.info_outline_rounded,
                              size: 18,
                              color: delta > 0
                                  ? AppColors.success
                                  : delta < 0
                                      ? AppColors.warning
                                      : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                delta > 0
                                    ? 'Tăng: +$delta ${medicine.unit ?? "viên"} (Nhập bổ sung)'
                                    : delta < 0
                                        ? 'Giảm: $delta ${medicine.unit ?? "viên"} (Đã dùng/hao hụt)'
                                        : 'Không thay đổi số lượng',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: delta > 0
                                      ? AppColors.success
                                      : delta < 0
                                          ? AppColors.warning
                                          : AppColors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    l10n?.cancel ?? 'Hủy',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState?.validate() ?? false) {
                      final newQty = int.parse(controller.text);
                      final diff = newQty - oldQty;
                      Navigator.pop(context);
                      if (diff != 0) {
                        ref
                            .read(medicineListProvider.notifier)
                            .updateQuantity(medicine.id, diff);
                        ScaffoldMessenger.of(context).clearSnackBars();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              diff > 0
                                  ? 'Đã tăng tồn kho +$diff ${medicine.unit ?? "viên"}'
                                  : 'Đã cập nhật tồn kho $diff ${medicine.unit ?? "viên"}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            duration: const Duration(milliseconds: 1800),
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                  ),
                  child: Text(
                    l10n?.confirm ?? 'Xác nhận',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final bool isLowStock = (medicine.quantity ?? 0) < 3;
    final iconColor = AppColors.primary;

    // Subtitle composition: e.g. "1 gói/lần · Khi cần"
    final subtitleParts = <String>[];
    final String dose = medicine.dosage ?? '1';
    final String u = (medicine.unit?.trim().isNotEmpty == true)
        ? medicine.unit!.trim().toLowerCase()
        : 'viên';
    String dosageText;
    if (double.tryParse(dose) != null) {
      dosageText = '$dose $u/lần';
    } else if (dose.toLowerCase().endsWith('viên') ||
        dose.toLowerCase().endsWith('gói') ||
        dose.toLowerCase().endsWith('ml')) {
      dosageText = '$dose/lần';
    } else {
      dosageText = dose;
    }
    subtitleParts.add(dosageText);

    if (medicine.frequency != null && medicine.frequency!.trim().isNotEmpty) {
      subtitleParts.add(_formatFrequency(context, medicine.frequency));
    }
    if (medicine.mealTiming != null && medicine.mealTiming != MealTiming.none) {
      subtitleParts.add(_formatMealTiming(context, medicine.mealTiming));
    }
    final subtitleText = subtitleParts.join(' · ');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isLowStock
              ? AppColors.error.withValues(alpha: 0.7)
              : AppColors.primary.withValues(alpha: 0.25),
          width: isLowStock ? 1.5 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isLowStock
                ? AppColors.error.withValues(alpha: 0.05)
                : AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ── Sleek Squircle Icon ──
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        iconColor.withValues(alpha: 0.12),
                        iconColor.withValues(alpha: 0.04),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    _getIconForShape(medicine.shape),
                    color: iconColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 16),

                // ── Info Column ──
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        medicine.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 5),

                      // ── Compact Subtext ──
                      Text(
                        subtitleText,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // ── Stepper Column ──
                if (isReadOnly)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isLowStock
                          ? AppColors.error.withValues(alpha: 0.1)
                          : AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${medicine.quantity ?? 0} ${medicine.unit ?? ""}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isLowStock ? AppColors.error : AppColors.primary,
                      ),
                    ),
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppQuantityStepper(
                        value: medicine.quantity ?? 0,
                        min: 0,
                        max: 9999,
                        isError: isLowStock,
                        onTapValue: () =>
                            _showQuickEditQuantityDialog(context, ref),
                        onChanged: (newVal) {
                          final delta = newVal - (medicine.quantity ?? 0);
                          if (delta == 0) return;
                          ref
                              .read(medicineListProvider.notifier)
                              .updateQuantity(medicine.id, delta);
                          ScaffoldMessenger.of(context).clearSnackBars();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                l10n?.success ?? 'Cập nhật số lượng thành công',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              duration: const Duration(milliseconds: 1500),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
