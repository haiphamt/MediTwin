import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../l10n/app_localizations.dart';

import '../../domain/models/medicine_model.dart';
import '../providers/medicine_list_provider.dart';

class MedicineDetailScreen extends ConsumerWidget {
  final String medicineId;
  final bool isReadOnly;

  const MedicineDetailScreen({
    super.key,
    required this.medicineId,
    this.isReadOnly = false,
  });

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
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final listAsync = ref.watch(medicineListProvider);
    final txsAsync = ref.watch(medicineTransactionsProvider(medicineId));

    final medicine = listAsync.value?.firstWhere(
      (m) => m.id == medicineId,
      orElse: () => _emptyMedicine(),
    );

    if (medicine == null || medicine.id.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Text(l10n?.medicineNotFound ?? 'Không tìm thấy thuốc'),
        ),
      );
    }

    final isLowStock = (medicine.quantity ?? 0) < 3;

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
      durationValue = 'Theo nhu cầu điều trị';
    }

    final isPersonalOtc =
        medicine.familyId == null &&
        medicine.ownerName == null &&
        medicine.prescriptionId == null &&
        medicine.type == MedicineType.otc;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n?.medicineDetailTitle ?? 'Chi tiết thuốc'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: isReadOnly
            ? null
            : [
                IconButton(
                  icon: const Icon(
                    Icons.edit_rounded,
                    color: AppColors.textPrimary,
                  ),
                  onPressed: () {
                    _showEditMedicineDialog(context, ref, medicine);
                  },
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.redAccent,
                  ),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(l10n?.delete ?? 'Xóa thuốc'),
                        content: Text(
                          '${l10n?.confirm ?? "Bạn có chắc chắn muốn xóa"} ${medicine.name}?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: Text(l10n?.cancel ?? 'Hủy'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: Text(
                              l10n?.delete ?? 'Xóa',
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      try {
                        await ref
                            .read(medicineListProvider.notifier)
                            .deleteMedicine(medicine.id);
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Chưa xóa được thuốc: $e')),
                          );
                        }
                        return;
                      }
                      if (context.mounted) {
                        context.pop();
                      }
                    }
                  },
                ),
              ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Read-only banner ──
            if (isReadOnly) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 16,
                ),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withAlpha(50)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.primary,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n?.sharedCabinetTitle ??
                            'Tủ thuốc chia sẻ - Chế độ Chỉ xem',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // ── Main Medicine Card (Phẳng, không lồng thẻ con) ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header: Icon thuốc (trái) & Tên thuốc + Badge Số lượng bên dưới (phải) ──
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Icon thuốc bên trái
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE3F3FC),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          _getIconForShape(medicine.shape),
                          size: 26,
                          color: const Color(0xFF0288D1),
                        ),
                      ),
                      const SizedBox(width: 14),
                      // Cột bên phải: Tên thuốc + Badge số lượng bên dưới
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              medicine.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                                fontSize: 18,
                                height: 1.25,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            // Badge số lượng đặt dưới tiêu đề tên thuốc
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isLowStock
                                    ? AppColors.error.withValues(alpha: 0.1)
                                    : AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isLowStock
                                      ? AppColors.error.withValues(alpha: 0.25)
                                      : AppColors.primary.withValues(
                                          alpha: 0.2,
                                        ),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (isLowStock) ...[
                                    const Icon(
                                      Icons.warning_amber_rounded,
                                      size: 13,
                                      color: AppColors.error,
                                    ),
                                    const SizedBox(width: 4),
                                  ],
                                  Text(
                                    '${medicine.quantity ?? 0} ${medicine.unit ?? (l10n?.unit ?? "Viên")}',
                                    style: TextStyle(
                                      color: isLowStock
                                          ? AppColors.error
                                          : AppColors.primary,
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
                  const Divider(
                    height: 1,
                    thickness: 0.8,
                    color: Color(0xFFEDF2F7),
                  ),
                  const SizedBox(height: 14),

                  // ── Section Title: Thông tin sử dụng ──
                  const Text(
                    'Thông tin sử dụng',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 14),

                  // ── 4 hàng thông tin trình bày trực tiếp trên card ──
                  // 1. Liều dùng
                  _MedicineDetailRow(
                    icon: Icons.local_pharmacy_outlined,
                    label: 'Liều dùng',
                    value: dosageValue,
                  ),
                  const SizedBox(height: 14),

                  // 2. Lịch uống
                  _MedicineDetailRow(
                    icon: Icons.access_time_rounded,
                    label: 'Lịch uống',
                    value: reminderValue,
                  ),
                  const SizedBox(height: 14),

                  // 3. Thời điểm
                  _MedicineDetailRow(
                    icon: Icons.restaurant_outlined,
                    label: 'Thời điểm',
                    value: mealTimingValue,
                  ),
                  const SizedBox(height: 14),

                  // 4. Thời gian
                  _MedicineDetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Thời gian',
                    value: durationValue,
                  ),

                  // 5. Chỉ định / Công dụng (nếu có)
                  if (medicine.indication != null &&
                      medicine.indication!.trim().isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _MedicineDetailRow(
                      icon: Icons.healing_outlined,
                      label: 'Công dụng / Chỉ định',
                      value: medicine.indication!.trim(),
                    ),
                  ],

                  // 6. Lưu ý (nếu có)
                  if (medicine.note != null &&
                      medicine.note!.trim().isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _MedicineDetailRow(
                      icon: Icons.info_outline_rounded,
                      label: 'Lưu ý',
                      value: medicine.note!.trim(),
                    ),
                  ],
                ],
              ),
            ),

            // ── Section Card: Lịch sử dùng thuốc (Transactions) ──
            // Quy tắc: Thuốc cá nhân không kê đơn (OTC cá nhân thuần túy) thì không hiển thị lịch sử trên giao diện (lưu trữ ngầm).
            if (!isPersonalOtc) ...[
              const SizedBox(height: 20),
              _buildSectionCard(
                context,
                title: l10n?.historyTitle ?? 'Lịch sử dùng thuốc',
                icon: Icons.history_rounded,
                child: txsAsync.when(
                  data: (txs) {
                    if (txs.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.history_toggle_off_rounded,
                                size: 36,
                                color: AppColors.textSecondary.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n?.emptyReminders ??
                                    'Chưa có lịch sử dùng thuốc',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: txs.length,
                      separatorBuilder: (_, __) =>
                          const Divider(height: 20, color: Color(0xFFF1F5F9)),
                      itemBuilder: (context, index) {
                        final tx = txs[index];
                        final isAdd = tx.type == 'add' || tx.type == 'refill';
                        final unit = medicine.unit ?? (l10n?.unit ?? 'viên');
                        final timeStr =
                            '${tx.createdAt.hour.toString().padLeft(2, '0')}:${tx.createdAt.minute.toString().padLeft(2, '0')} • ${tx.createdAt.day.toString().padLeft(2, '0')}/${tx.createdAt.month.toString().padLeft(2, '0')}/${tx.createdAt.year}';

                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isAdd
                                ? const Color(0xFFF0FDF4)
                                : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isAdd
                                  ? const Color(0xFFDCFCE7)
                                  : const Color(0xFFE2E8F0),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Hàng 1: Người thực hiện + Badge số lượng & hành động
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // Icon chỉ báo
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: isAdd
                                          ? AppColors.success.withValues(
                                              alpha: 0.15,
                                            )
                                          : AppColors.primary.withValues(
                                              alpha: 0.12,
                                            ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      isAdd
                                          ? Icons.add_circle_outline_rounded
                                          : Icons.medication_rounded,
                                      color: isAdd
                                          ? AppColors.success
                                          : AppColors.primary,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  // Tên người dùng / Người uống
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          tx.userName ??
                                              (isAdd
                                                  ? 'Thành viên gia đình'
                                                  : 'Người thân'),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: AppColors.textPrimary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          timeStr,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  // Badge Hành động & Số lượng: "Đã uống 1 viên" hoặc "+10 viên"
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isAdd
                                          ? AppColors.success.withValues(
                                              alpha: 0.12,
                                            )
                                          : AppColors.primary.withValues(
                                              alpha: 0.1,
                                            ),
                                      borderRadius: BorderRadius.circular(100),
                                      border: Border.all(
                                        color: isAdd
                                            ? AppColors.success.withValues(
                                                alpha: 0.3,
                                              )
                                            : AppColors.primary.withValues(
                                                alpha: 0.25,
                                              ),
                                        width: 0.8,
                                      ),
                                    ),
                                    child: Text(
                                      isAdd
                                          ? '+${tx.quantityDelta.abs()} $unit'
                                          : 'Đã uống ${tx.quantityDelta.abs()} $unit',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        color: isAdd
                                            ? const Color(0xFF15803D)
                                            : AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              // Hàng 2: Ghi chú cữ thuốc (nếu có)
                              if (tx.notes != null &&
                                  tx.notes!.trim().isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: const Color(0xFFE8EEF5),
                                      width: 0.8,
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.chat_bubble_outline_rounded,
                                        size: 13,
                                        color: AppColors.textSecondary,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          tx.notes!.trim(),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF475569),
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (_, __) => Center(
                    child: Text(l10n?.errorLoadingData ?? 'Lỗi tải lịch sử'),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  void _showEditMedicineDialog(
    BuildContext context,
    WidgetRef ref,
    MedicineModel medicine,
  ) {
    final l10n = AppLocalizations.of(context);
    final nameController = TextEditingController(text: medicine.name);
    final dosageController = TextEditingController(text: medicine.dosage ?? '');
    final quantityController = TextEditingController(
      text: '${medicine.quantity ?? 0}',
    );
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n?.editStock ?? 'Chỉnh sửa thuốc'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: l10n?.medicineName ?? 'Tên thuốc',
                  ),
                  validator: (val) =>
                      AppValidators.required(val, context: context),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: dosageController,
                  decoration: InputDecoration(
                    labelText: l10n?.dosage ?? 'Liều dùng',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: quantityController,
                  decoration: InputDecoration(
                    labelText: l10n?.quantity ?? 'Số lượng',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (val) =>
                      AppValidators.positiveNumber(val, context: context),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n?.cancel ?? 'Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final updated = medicine.copyWith(
                  name: nameController.text.trim(),
                  dosage: dosageController.text.trim(),
                  quantity: int.tryParse(quantityController.text.trim()),
                );
                try {
                  await ref
                      .read(medicineListProvider.notifier)
                      .updateMedicine(updated);
                  if (context.mounted) Navigator.pop(context);
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Chưa lưu được thuốc: $e')),
                    );
                  }
                }
              }
            },
            child: Text(l10n?.save ?? 'Lưu'),
          ),
        ],
      ),
    );
  }

  MedicineModel _emptyMedicine() {
    return const MedicineModel(id: '', name: '', type: MedicineType.otc);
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
          width: 38,
          height: 38,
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
