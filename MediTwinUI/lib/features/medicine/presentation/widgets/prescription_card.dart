import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/prescription_model.dart';
import '../../domain/models/medicine_model.dart';
import '../providers/medicine_list_provider.dart';

class PrescriptionCard extends StatelessWidget {
  final PrescriptionModel prescription;
  final Function(String) onMedicineTap;
  final VoidCallback onTap;
  final bool showBadge;
  final bool isReadOnly;

  const PrescriptionCard({
    super.key,
    required this.prescription,
    required this.onMedicineTap,
    required this.onTap,
    this.showBadge = false,
    this.isReadOnly = false,
  });

  bool get _hasLowStock {
    return prescription.medicines.any((m) => (m.quantity ?? 0) < 3);
  }

  void _showQuickEditQuantityDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController(text: '${prescription.quantity}');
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
                  'Nhập số lượng mới cho đơn thuốc "${prescription.displayTitle}":',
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
                    if (n == null || n < 1) {
                      return 'Số lượng phải từ 1 trở lên';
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
                  final delta = newQty - prescription.quantity;
                  Navigator.pop(context);
                  if (delta != 0) {
                    ref.read(prescriptionListProvider.notifier)
                        .updatePrescriptionQuantity(prescription.id, delta);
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('dd/MM/yyyy');
    final hasLowStock = _hasLowStock;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: hasLowStock
              ? AppColors.error.withValues(alpha: 0.7)
              : AppColors.primary.withValues(alpha: 0.25),
          width: hasLowStock ? 1.5 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: hasLowStock
                ? AppColors.error.withValues(alpha: 0.05)
                : AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Prescription Header ──
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Icon
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primary.withValues(alpha: 0.18),
                          AppColors.primary.withValues(alpha: 0.06),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.receipt_long_rounded,
                        color: AppColors.primary, size: 22),
                  ),
                  const SizedBox(width: 14),
                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          prescription.displayTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined,
                                size: 12, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                dateFormat.format(prescription.date),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Icon(Icons.medication_outlined,
                                size: 12, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(
                              '${prescription.medicines.length} loại',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (isReadOnly)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Số lượng: ${prescription.quantity}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                          fontSize: 13,
                        ),
                      ),
                    )
                  else
                    // Stepper for prescription packages quantity
                    Consumer(
                      builder: (context, ref, _) {
                        return Container(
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
                                  if (prescription.quantity > 1) {
                                    ref.read(prescriptionListProvider.notifier)
                                        .updatePrescriptionQuantity(prescription.id, -1);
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
                                  }
                                },
                                behavior: HitTestBehavior.opaque,
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(12, 7, 6, 7),
                                  child: Icon(
                                    Icons.remove_rounded,
                                    size: 16,
                                    color: prescription.quantity > 1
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
                                    '${prescription.quantity}',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                              // Plus button
                              GestureDetector(
                                onTap: () {
                                  ref.read(prescriptionListProvider.notifier)
                                      .updatePrescriptionQuantity(prescription.id, 1);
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
                        );
                      },
                    ),
                ],
              ),
            ),
          ),

          // ── Medicines List ──
          if (prescription.medicines.isNotEmpty)
            Container(
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.04),
                    AppColors.primary.withValues(alpha: 0.01),
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  width: 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  for (int i = 0; i < prescription.medicines.length; i++) ...[
                    _MedicineRow(
                      medicine: prescription.medicines[i],
                      onTap: () =>
                          onMedicineTap(prescription.medicines[i].id),
                    ),
                    if (i < prescription.medicines.length - 1)
                      Divider(
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                        color: AppColors.border.withValues(alpha: 0.7),
                      ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _MedicineRow extends StatelessWidget {
  final MedicineModel medicine;
  final VoidCallback onTap;

  const _MedicineRow({required this.medicine, required this.onTap});

  IconData _iconForShape(MedicineShape? shape) {
    switch (shape) {
      case MedicineShape.capsule:
        return Icons.medication_liquid_rounded;
      case MedicineShape.liquid:
        return Icons.local_drink_rounded;
      default:
        return Icons.medication_rounded;
    }
  }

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Subtitle composition: e.g. "1 viên · Sau ăn · 2 lần/ngày"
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

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Small shape icon
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(_iconForShape(medicine.shape),
                  color: AppColors.primary, size: 18),
            ),
            const SizedBox(width: 12),
            // Name + clean inline details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    medicine.name,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  // Compact subtext row
                  Text(
                    subtitleText,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Right: Quantity (clean text line, no boxes)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.inventory_2_outlined,
                        size: 11, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      '${medicine.quantity ?? 0} ${medicine.unit ?? 'viên'}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: (medicine.quantity ?? 0) < 3
                            ? AppColors.error
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
