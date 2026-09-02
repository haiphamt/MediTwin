import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
                      await ref
                          .read(medicineListProvider.notifier)
                          .deleteMedicine(medicine.id);
                      if (context.mounted) {
                        context.pop();
                      }
                    }
                  },
                ),
              ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                    Text(
                      l10n?.sharedCabinetTitle ??
                          'Tủ thuốc chia sẻ - Chế độ Chỉ xem',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            // Medicine Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isLowStock
                      ? Colors.red.withValues(alpha: 0.5)
                      : AppColors.border.withValues(alpha: 0.8),
                  width: isLowStock ? 1.5 : 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isLowStock
                          ? Colors.red.withValues(alpha: 0.1)
                          : const Color(0xFF0EA5E9).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getIconForShape(medicine.shape),
                      size: 64,
                      color: isLowStock ? Colors.red : const Color(0xFF0EA5E9),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    medicine.name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${l10n?.unit ?? "Đơn vị tính"}: ${medicine.unit ?? (l10n?.unit ?? "Viên")}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (isLowStock) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.red.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            size: 16,
                            color: Colors.red,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              '${l10n?.lowStockWarning ?? "Sắp hết!"} ${medicine.quantity ?? 0} ${medicine.unit ?? ""}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${l10n?.quantity ?? "Số lượng trong tủ"}: ${medicine.quantity ?? 0} ${medicine.unit ?? ""}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.success.withValues(alpha: 0.8),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Card 1: Hướng dẫn sử dụng & Liều dùng (Usage & Dosage)
            _buildSectionCard(
              context,
              title: l10n?.dosage ?? 'Liều dùng & Cách dùng',
              icon: Icons.auto_stories_rounded,
              child: Column(
                children: [
                  _buildDetailRow(
                    context,
                    Icons.medication_outlined,
                    l10n?.dosage ?? 'Liều dùng',
                    '${medicine.dosage ?? ""} (${medicine.frequency ?? "1"} ${l10n?.timesPerDay ?? "lần/ngày"})',
                  ),
                  if (medicine.reminderTimes != null &&
                      medicine.reminderTimes!.isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1, color: AppColors.border),
                    ),
                    _buildDetailRow(
                      context,
                      Icons.access_time_rounded,
                      l10n?.reminders ?? 'Nhắc nhở uống',
                      medicine.reminderTimes!.join(', '),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Card 2: Lịch sử giao dịch (Transactions)
            _buildSectionCard(
              context,
              title: l10n?.historyTitle ?? 'Lịch sử dùng thuốc',
              icon: Icons.history_rounded,
              child: txsAsync.when(
                data: (txs) {
                  if (txs.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: Text(
                          l10n?.emptyReminders ?? 'Chưa có lịch sử giao dịch',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: txs.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, color: AppColors.border),
                    itemBuilder: (context, index) {
                      final tx = txs[index];
                      final isAdd = tx.type == 'add';
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isAdd
                                    ? AppColors.success.withValues(alpha: 0.1)
                                    : AppColors.error.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isAdd
                                    ? Icons.add_rounded
                                    : Icons.remove_rounded,
                                color: isAdd
                                    ? AppColors.success
                                    : AppColors.error,
                                size: 16,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isAdd
                                        ? (l10n?.addStock ?? 'Thêm vào tủ')
                                        : (l10n?.takeNow ?? 'Đã sử dụng'),
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '${tx.createdAt.hour.toString().padLeft(2, '0')}:${tx.createdAt.minute.toString().padLeft(2, '0')} - ${tx.createdAt.day}/${tx.createdAt.month}/${tx.createdAt.year}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${isAdd ? '+' : '-'}${tx.quantityDelta.abs()}',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: isAdd
                                    ? AppColors.success
                                    : AppColors.error,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => Center(
                  child: Text(l10n?.errorLoadingData ?? 'Lỗi tải lịch sử'),
                ),
              ),
            ),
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
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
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

  Widget _buildDetailRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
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
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final updated = medicine.copyWith(
                  name: nameController.text.trim(),
                  dosage: dosageController.text.trim(),
                  quantity: int.tryParse(quantityController.text.trim()),
                );
                ref.read(medicineListProvider.notifier).updateMedicine(updated);
                Navigator.pop(context);
              }
            },
            child: Text(l10n?.save ?? 'Lưu'),
          ),
        ],
      ),
    );
  }

  MedicineModel _emptyMedicine() {
    return MedicineModel(id: '', name: '', type: MedicineType.otc);
  }
}
