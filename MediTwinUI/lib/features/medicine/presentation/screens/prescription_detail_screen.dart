import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/models/prescription_model.dart';
import '../../domain/models/medicine_model.dart';
import '../providers/medicine_list_provider.dart';

class PrescriptionDetailScreen extends ConsumerWidget {
  final String prescriptionId;
  final bool isReadOnly;

  const PrescriptionDetailScreen({
    super.key,
    required this.prescriptionId,
    this.isReadOnly = false,
  });

  void _confirmDeletePrescription(
    BuildContext context,
    WidgetRef ref,
    PrescriptionModel prescription,
  ) {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        return AlertDialog(
          backgroundColor: theme.colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
          contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.error,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n?.delete ?? 'Xóa đơn thuốc',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            '${l10n?.confirm ?? "Bạn có chắc chắn muốn xóa"} "${prescription.displayTitle}"?',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              height: 1.4,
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
                Navigator.pop(context);
                ref
                    .read(prescriptionListProvider.notifier)
                    .deletePrescription(prescription.id);
                context.pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(100),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
              ),
              child: Text(
                l10n?.delete ?? 'Xóa',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final prescriptionListAsync = ref.watch(prescriptionListProvider);

    final prescription = prescriptionListAsync.value?.firstWhere(
      (p) => p.id == prescriptionId,
      orElse: () => PrescriptionModel(
        id: '',
        doctorName: '',
        date: DateTime(2026),
        diagnosis: '',
        medicines: [],
      ),
    );

    final isInvalid = prescription == null || prescription.id.isEmpty;

    if (isInvalid) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n?.prescriptionDetailTitle ?? 'Chi tiết đơn thuốc'),
        ),
        body: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 64,
                    color: theme.colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n?.emptyPrescriptions ??
                        'Không tìm thấy thông tin đơn thuốc',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => context.pop(),
                    child: Text(l10n?.back ?? 'Quay lại'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final dateFormat = DateFormat('dd/MM/yyyy');
    final formattedDate = dateFormat.format(prescription.date);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n?.prescriptionDetailTitle ?? 'Chi tiết đơn thuốc'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: isReadOnly
            ? null
            : [
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                  ),
                  onPressed: () =>
                      _confirmDeletePrescription(context, ref, prescription),
                ),
                const SizedBox(width: 4),
              ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Read-only banner ──
            if (isReadOnly) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 12,
                ),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.primary.withAlpha(50)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      color: AppColors.primary,
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n?.sharedCabinetTitle ??
                            'Tủ thuốc chia sẻ – Chỉ xem',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // ── Prescription Hero Card (Ảnh mẫu trên cùng) ──
            _PrescriptionHeroCard(
              prescription: prescription,
              formattedDate: formattedDate,
              l10n: l10n,
            ),

            const SizedBox(height: 24),

            // ── Danh sách thuốc kê đơn heading ──
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 14),
              child: Text(
                'Danh sách thuốc kê đơn (${prescription.medicines.length})',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  fontSize: 18,
                ),
              ),
            ),

            if (prescription.medicines.isEmpty)
              const _EmptyMedicines()
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: prescription.medicines.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  return _MedicineCard(
                    medicine: prescription.medicines[index],
                    l10n: l10n,
                    isReadOnly: isReadOnly,
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Prescription Hero Card — Nền xanh chuẩn theo mẫu ảnh
// ─────────────────────────────────────────────────────────────────────────────

class _PrescriptionHeroCard extends StatelessWidget {
  final PrescriptionModel prescription;
  final String formattedDate;
  final AppLocalizations? l10n;

  const _PrescriptionHeroCard({
    required this.prescription,
    required this.formattedDate,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final doctorStr = prescription.doctorName.isEmpty
        ? (l10n?.guest ?? 'Chưa rõ')
        : prescription.doctorName;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xFF6B9BFA),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6B9BFA).withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Hàng 1: Tên đơn thuốc + Badge 'Đơn thuốc' ──
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  prescription.displayTitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 20,
                    height: 1.25,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  l10n?.prescription ?? 'Đơn thuốc',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),

          // ── Đường kẻ phân cách mờ ──
          Container(
            height: 0.8,
            color: Colors.white.withValues(alpha: 0.25),
            margin: const EdgeInsets.symmetric(vertical: 14),
          ),

          // ── Hàng 2: Bác sĩ: BS. ... ──
          Row(
            children: [
              Icon(
                Icons.person_outline_rounded,
                size: 16,
                color: Colors.white.withValues(alpha: 0.9),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Bác sĩ: $doctorStr',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.95),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // ── Hàng 3: Ngày cấp đơn: dd/MM/yyyy ──
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 15,
                color: Colors.white.withValues(alpha: 0.9),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Ngày cấp đơn: $formattedDate',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.95),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Medicine Card — Thiết kế chuẩn theo ảnh mẫu từng thuốc
// ─────────────────────────────────────────────────────────────────────────────

class _MedicineCard extends StatelessWidget {
  final MedicineModel medicine;
  final AppLocalizations? l10n;
  final bool isReadOnly;

  const _MedicineCard({
    required this.medicine,
    required this.l10n,
    this.isReadOnly = false,
  });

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

  String _formatMealTiming(MealTiming? timing, AppLocalizations? l10n) {
    switch (timing) {
      case MealTiming.before:
        return l10n?.mealTimingBefore ?? 'Trước khi ăn';
      case MealTiming.after:
        return l10n?.mealTimingAfter ?? 'Sau khi ăn';
      case MealTiming.withMeal:
        return l10n?.mealTimingWithMeal ?? 'Trong bữa ăn';
      case MealTiming.none:
        return 'Không yêu cầu';
      default:
        return 'Sau khi ăn';
    }
  }

  String _formatDosage({
    required String? dosage,
    required String? unit,
    required String? frequency,
    AppLocalizations? l10n,
  }) {
    final dose = dosage?.trim() ?? '1';
    final u = (unit?.trim().isNotEmpty == true) ? unit!.trim() : 'viên';

    String doseFormatted;
    final isDoseNumeric = double.tryParse(dose) != null;
    if (isDoseNumeric) {
      doseFormatted = '$dose ${u.toLowerCase()}/lần';
    } else if (dose.toLowerCase().endsWith('viên') ||
        dose.toLowerCase().endsWith('gói') ||
        dose.toLowerCase().endsWith('ml')) {
      doseFormatted = '$dose/lần';
    } else {
      doseFormatted = dose;
    }

    String freqFormatted = '';
    if (frequency != null && frequency.trim().isNotEmpty) {
      final freq = frequency.trim();
      final isFreqNumeric = double.tryParse(freq) != null;
      if (isFreqNumeric) {
        freqFormatted = '$freq lần/ngày';
      } else {
        freqFormatted = freq;
      }
    }

    if (freqFormatted.isNotEmpty) {
      return '$doseFormatted ($freqFormatted)';
    }
    return doseFormatted;
  }

  @override
  Widget build(BuildContext context) {
    // 1. Liều dùng (Dosage & Frequency) -> ví dụ: 1 viên/lần (2 lần/ngày)
    final dosageValue = _formatDosage(
      dosage: medicine.dosage,
      unit: medicine.unit,
      frequency: medicine.frequency,
      l10n: l10n,
    );

    // 2. Lịch uống (Reminder Times)
    final reminderValue =
        (medicine.reminderTimes != null && medicine.reminderTimes!.isNotEmpty)
        ? medicine.reminderTimes!.join(', ')
        : 'Chưa đặt lịch';

    // 3. Thời điểm (Meal Timing)
    final mealTimingValue = _formatMealTiming(medicine.mealTiming, l10n);

    // 4. Thời gian (Duration)
    String durationValue;
    if (medicine.duration != null && medicine.duration! > 0) {
      durationValue = 'Uống trong ${medicine.duration} ngày';
    } else if (medicine.startDate != null && medicine.endDate != null) {
      final start = DateFormat('dd/MM/yyyy').format(medicine.startDate!);
      final end = DateFormat('dd/MM/yyyy').format(medicine.endDate!);
      durationValue = '$start - $end';
    } else {
      durationValue = 'Theo chỉ định của bác sĩ';
    }

    // 5. Tổng số lượng
    final totalQuantityValue =
        '${medicine.quantity ?? 0} ${medicine.unit ?? (l10n?.unit ?? "viên")}';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE8EEF5), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0x081E3A5F),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () {
            context.push(
              '/medicine-detail/${medicine.id}',
              extra: {'isReadOnly': isReadOnly},
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header: Icon thuốc (nền xanh nhạt) + Tên thuốc + Badge Tổng số lượng ──
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3F3FC),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        _iconForShape(medicine.shape),
                        size: 26,
                        color: const Color(0xFF0288D1),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            medicine.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                              fontSize: 17.5,
                              height: 1.25,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          // Badge tổng số lượng cần uống đồng bộ màn hình bên ngoài
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3.5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.primary.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.inventory_2_outlined,
                                  size: 13,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Tổng số lượng: $totalQuantityValue',
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // ── Inner Container: Khung chi tiết các hàng kèm icon ──
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAFCFF),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFEDF2F7),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      // 1. Liều dùng
                      _MedicineDetailRow(
                        icon: Icons.local_pharmacy_outlined,
                        label: 'Liều dùng',
                        value: dosageValue,
                      ),
                      const Divider(
                        height: 20,
                        thickness: 0.8,
                        color: Color(0xFFEDF2F7),
                      ),

                      // 2. Lịch uống
                      _MedicineDetailRow(
                        icon: Icons.access_time_rounded,
                        label: 'Lịch uống',
                        value: reminderValue,
                      ),
                      const Divider(
                        height: 20,
                        thickness: 0.8,
                        color: Color(0xFFEDF2F7),
                      ),

                      // 3. Thời điểm
                      _MedicineDetailRow(
                        icon: Icons.restaurant_outlined,
                        label: 'Thời điểm',
                        value: mealTimingValue,
                      ),
                      const Divider(
                        height: 20,
                        thickness: 0.8,
                        color: Color(0xFFEDF2F7),
                      ),

                      // 4. Thời gian
                      _MedicineDetailRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Thời gian',
                        value: durationValue,
                      ),
                      const Divider(
                        height: 20,
                        thickness: 0.8,
                        color: Color(0xFFEDF2F7),
                      ),

                      // 5. Tổng số lượng
                      _MedicineDetailRow(
                        icon: Icons.inventory_2_outlined,
                        label: 'Tổng số lượng cần uống',
                        value: totalQuantityValue,
                      ),

                      // 6. Lưu ý (nếu có)
                      if (medicine.note != null &&
                          medicine.note!.trim().isNotEmpty) ...[
                        const Divider(
                          height: 20,
                          thickness: 0.8,
                          color: Color(0xFFEDF2F7),
                        ),
                        _MedicineDetailRow(
                          icon: Icons.info_outline_rounded,
                          label: 'Lưu ý',
                          value: medicine.note!.trim(),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // ── Link CTA: Xem chi tiết & lịch sử dùng thuốc ──
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Xem chi tiết & lịch sử dùng thuốc',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 11,
                      color: AppColors.primary,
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

// ─────────────────────────────────────────────────────────────────────────────
// Medicine Detail Row — 1 dòng thông tin với icon vuông bo góc
// ─────────────────────────────────────────────────────────────────────────────

class _MedicineDetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MedicineDetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFFEFF4FE),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Empty state
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyMedicines extends StatelessWidget {
  const _EmptyMedicines();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.medication_outlined,
            size: 48,
            color: AppColors.textSecondary.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 12),
          Text(
            'Không có thuốc trong đơn này',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
