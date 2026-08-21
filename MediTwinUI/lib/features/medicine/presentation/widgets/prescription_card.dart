import 'package:flutter/material.dart';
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

  const PrescriptionCard({
    super.key,
    required this.prescription,
    required this.onMedicineTap,
    required this.onTap,
    this.showBadge = false,
  });

  bool get _isActive {
    return prescription.medicines.any((m) {
      if (m.reminderTimes != null && m.reminderTimes!.isNotEmpty) return true;
      if (m.duration != null) {
        final endDate = prescription.date.add(Duration(days: m.duration!));
        if (endDate.isAfter(DateTime.now())) return true;
      }
      return false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('dd/MM/yyyy');
    final isActive = _isActive;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive
              ? AppColors.primary.withValues(alpha: 0.35)
              : AppColors.border,
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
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
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined,
                                size: 12, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(
                              'Ngày cấp: ${dateFormat.format(prescription.date)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.person_outline_rounded,
                                size: 12, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                prescription.doctorName,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              '•',
                              style: TextStyle(
                                  color: AppColors.textSecondary, fontSize: 10),
                            ),
                            const SizedBox(width: 8),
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
                  // Stepper for prescription packages quantity
                  Consumer(
                    builder: (context, ref, _) {
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: () {
                              if (prescription.quantity > 1) {
                                ref.read(prescriptionListProvider.notifier)
                                    .updatePrescriptionQuantity(prescription.id, -1);
                              }
                            },
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: prescription.quantity > 1
                                      ? AppColors.border
                                      : AppColors.border.withValues(alpha: 0.4),
                                  width: 1.2,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.remove_rounded,
                                size: 12,
                                color: prescription.quantity > 1
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary.withValues(alpha: 0.3),
                              ),
                            ),
                          ),
                          Container(
                            constraints: const BoxConstraints(minWidth: 28),
                            alignment: Alignment.center,
                            child: Text(
                              '${prescription.quantity}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              ref.read(prescriptionListProvider.notifier)
                                  .updatePrescriptionQuantity(prescription.id, 1);
                            },
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.add_rounded,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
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
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: AppColors.border.withValues(alpha: 0.6)),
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
                  // Line 1: Dosage & Meal timing
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'Liều dùng: ${medicine.dosage ?? '1'} ${medicine.unit?.toLowerCase() ?? 'viên'}${medicine.mealTiming != null && medicine.mealTiming != MealTiming.none ? '  •  ${_formatMealTiming(medicine.mealTiming)}' : ''}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                            fontSize: 11.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  // Line 2: Frequency
                  if (medicine.frequency != null && medicine.frequency!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Tần suất: ${_formatFrequency(medicine.frequency)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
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
