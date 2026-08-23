import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:meditwin/core/theme/app_colors.dart';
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

  String _formatFrequency(String? freq) {
    if (freq == null || freq.trim().isEmpty) return '';
    final isNumeric = double.tryParse(freq.trim()) != null;
    if (isNumeric) {
      return '$freq lần/ngày';
    }
    return freq;
  }

  String _formatMealTiming(MealTiming? timing) {
    switch (timing) {
      case MealTiming.before: return 'Trước ăn';
      case MealTiming.after: return 'Sau ăn';
      case MealTiming.withMeal: return 'Trong bữa ăn';
      case MealTiming.none: return 'Không quan trọng';
      default: return '';
    }
  }

  IconData _getIconForShape(MedicineShape? shape) {
    switch (shape) {
      case MedicineShape.pill: return Icons.medication_rounded;
      case MedicineShape.capsule: return Icons.medication_liquid_rounded;
      case MedicineShape.liquid: return Icons.local_drink_rounded;
      default: return Icons.medication_rounded;
    }
  }

  void _confirmUpdateQuantity(BuildContext context, WidgetRef ref, int change) {
    final title = change > 0 ? 'Tăng số lượng' : 'Giảm số lượng';
    final actionText = change > 0 ? 'tăng thêm' : 'giảm đi';
    final content = 'Bạn có chắc chắn muốn $actionText 1 đơn vị cho thuốc "${medicine.name}" không?';

    showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        return AlertDialog(
          backgroundColor: theme.colorScheme.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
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
                child: const Icon(Icons.help_outline_rounded, color: AppColors.primary, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            content,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Hủy',
                style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ref.read(medicineListProvider.notifier).updateQuantity(medicine.id, change);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(100),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              child: const Text('Xác nhận', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showQuickEditQuantityDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController(text: '${medicine.quantity ?? 0}');
    controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: controller.text.length,
    );
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        return AlertDialog(
          backgroundColor: theme.colorScheme.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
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
                child: const Icon(Icons.edit_rounded, color: AppColors.primary, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Chỉnh sửa số lượng',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nhập số lượng mới cho thuốc "${medicine.name}":',
                  style: theme.textTheme.bodyMedium?.copyWith(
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
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.primary, width: 2),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Vui lòng nhập số lượng';
                    }
                    final n = int.tryParse(val);
                    if (n == null || n < 0) {
                      return 'Số lượng không hợp lệ';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Hủy',
                style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  final newQty = int.parse(controller.text);
                  Navigator.pop(context);
                  ref.read(medicineListProvider.notifier).updateMedicine(
                    medicine.copyWith(quantity: newQty),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(100),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              child: const Text('Xác nhận', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final bool isLowStock = (medicine.quantity ?? 0) < 3;
    final iconColor = AppColors.primary;

    // Subtitle composition: e.g. "1 gói · Khi cần"
    final subtitleParts = <String>[];
    final String dose = medicine.dosage ?? '1';
    final String u = medicine.unit?.toLowerCase() ?? 'viên';
    String dosageText = '$dose $u';
    if (dose.toLowerCase().contains(u.toLowerCase())) {
      dosageText = dose;
    }
    subtitleParts.add(dosageText);

    if (medicine.frequency != null && medicine.frequency!.trim().isNotEmpty) {
      subtitleParts.add(_formatFrequency(medicine.frequency));
    } else if (medicine.mealTiming != null && medicine.mealTiming != MealTiming.none) {
      subtitleParts.add(_formatMealTiming(medicine.mealTiming));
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
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 12.5,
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
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isLowStock 
                          ? AppColors.error.withValues(alpha: 0.1) 
                          : AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${medicine.quantity ?? 0} ${medicine.unit ?? "Viên"}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isLowStock ? AppColors.error : AppColors.primary,
                        fontSize: 13,
                      ),
                    ),
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(
                            color: AppColors.border.withValues(alpha: 0.8),
                            width: 1.0,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Minus button
                            GestureDetector(
                              onTap: () {
                                if ((medicine.quantity ?? 0) > 0) {
                                  if (medicine.familyId == null) {
                                    ref.read(medicineListProvider.notifier).updateQuantity(medicine.id, -1);
                                    ScaffoldMessenger.of(context).clearSnackBars();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: const Text(
                                          'Bạn đã sử dụng thuốc',
                                          style: TextStyle(fontWeight: FontWeight.w600),
                                        ),
                                        behavior: SnackBarBehavior.floating,
                                        backgroundColor: AppColors.primary,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        duration: const Duration(milliseconds: 1500),
                                      ),
                                    );
                                  } else {
                                    _confirmUpdateQuantity(context, ref, -1);
                                  }
                                }
                              },
                              behavior: HitTestBehavior.opaque,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(12, 7, 6, 7),
                                child: Icon(
                                  Icons.remove_rounded,
                                  size: 16,
                                  color: (medicine.quantity ?? 0) > 0
                                      ? AppColors.textPrimary
                                      : AppColors.textSecondary.withValues(alpha: 0.3),
                                ),
                              ),
                            ),
                            // Quantity display
                            GestureDetector(
                              onTap: () => _showQuickEditQuantityDialog(context, ref),
                              behavior: HitTestBehavior.opaque,
                              child: Container(
                                constraints: const BoxConstraints(minWidth: 28),
                                alignment: Alignment.center,
                                child: Text(
                                  '${medicine.quantity ?? 0}',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: isLowStock ? AppColors.error : AppColors.textPrimary,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                            // Plus button
                            GestureDetector(
                              onTap: () {
                                if (medicine.familyId == null) {
                                  ref.read(medicineListProvider.notifier).updateQuantity(medicine.id, 1);
                                  ScaffoldMessenger.of(context).clearSnackBars();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: const Text(
                                        'Bạn đã sử dụng thuốc',
                                        style: TextStyle(fontWeight: FontWeight.w600),
                                      ),
                                      behavior: SnackBarBehavior.floating,
                                      backgroundColor: AppColors.primary,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      duration: const Duration(milliseconds: 1500),
                                    ),
                                  );
                                } else {
                                  _confirmUpdateQuantity(context, ref, 1);
                                }
                              },
                              behavior: HitTestBehavior.opaque,
                              child: const Padding(
                                padding: EdgeInsets.fromLTRB(6, 7, 12, 7),
                                child: Icon(
                                  Icons.add_rounded,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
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
