import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_validators.dart';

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
    final listAsync = ref.watch(medicineListProvider);
    final txsAsync = ref.watch(medicineTransactionsProvider(medicineId));

    final medicine = listAsync.value?.firstWhere(
      (m) => m.id == medicineId,
      orElse: () => _emptyMedicine(),
    );

    if (medicine == null || medicine.id.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Không tìm thấy thuốc')),
      );
    }

    final isLowStock = (medicine.quantity ?? 0) < 3;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Chi tiết thuốc'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: isReadOnly ? null : [
          IconButton(
            icon: const Icon(Icons.edit_rounded, color: AppColors.textPrimary),
            onPressed: () {
              _showEditMedicineDialog(context, ref, medicine);
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Xóa thuốc'),
                  content: Text('Bạn có chắc chắn muốn xóa thuốc ${medicine.name}?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Hủy'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Xóa', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await ref.read(medicineListProvider.notifier).deleteMedicine(medicine.id);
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
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withAlpha(50)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Tủ thuốc chia sẻ - Chế độ Chỉ xem',
                      style: TextStyle(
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
                  color: isLowStock ? Colors.red.withValues(alpha: 0.5) : AppColors.border.withValues(alpha: 0.8),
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
                    'Đơn vị tính: ${medicine.unit ?? 'Viên'}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (isLowStock) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.warning_amber_rounded, size: 16, color: Colors.red),
                          const SizedBox(width: 6),
                          Text(
                            'Sắp hết! Còn lại: ${medicine.quantity ?? 0} ${medicine.unit ?? 'Viên'}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Số lượng trong tủ: ${medicine.quantity ?? 0} ${medicine.unit ?? 'Viên'}',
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
              title: 'Liều dùng & Cách dùng',
              icon: Icons.auto_stories_rounded,
              child: Column(
                children: [
                  _buildDetailRow(
                    context,
                    Icons.medication_outlined,
                    'Liều dùng',
                    '${medicine.dosage ?? 'Chưa xác định'} (${medicine.frequency ?? '1'} lần/ngày)',
                  ),
                  if (medicine.reminderTimes != null && medicine.reminderTimes!.isNotEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1, color: AppColors.border),
                    ),
                    _buildDetailRow(
                      context,
                      Icons.access_time_rounded,
                      'Nhắc nhở uống',
                      medicine.reminderTimes!.join(', '),
                    ),
                  ],
                  if (medicine.mealTiming != null) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1, color: AppColors.border),
                    ),
                    _buildDetailRow(
                      context,
                      Icons.restaurant_rounded,
                      'Thời điểm uống',
                      _formatMealTiming(medicine.mealTiming),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Card 2: Công dụng & Chỉ định (Indications) - Highlighted Box
            if (medicine.indication != null && medicine.indication!.isNotEmpty) ...[
              _buildSectionCard(
                context,
                title: 'Công dụng & Chỉ định',
                icon: Icons.info_outline_rounded,
                headerColor: AppColors.primary,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.secondary.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    medicine.indication!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textPrimary,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Card 3: Thời gian điều trị & Ghi chú (Period & Notes)
            if ((medicine.startDate != null) || (medicine.note != null && medicine.note!.isNotEmpty)) ...[
              _buildSectionCard(
                context,
                title: 'Thông tin điều trị & Ghi chú',
                icon: Icons.description_outlined,
                child: Column(
                  children: [
                    if (medicine.startDate != null) ...[
                      _buildDetailRow(
                        context,
                        Icons.calendar_month_rounded,
                        'Thời gian điều trị',
                        '${_formatDate(medicine.startDate)} - ${_formatDate(medicine.endDate) ?? "Chưa xác định"}',
                      ),
                    ],
                    if (medicine.startDate != null && medicine.note != null && medicine.note!.isNotEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(height: 1, color: AppColors.border),
                      ),
                    if (medicine.note != null && medicine.note!.isNotEmpty) ...[
                      _buildDetailRow(
                        context,
                        Icons.notes_rounded,
                        'Ghi chú bổ sung',
                        medicine.note!,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Lịch sử biến động kho (Cabinet History)
            _buildSectionCard(
              context,
              title: 'Lịch sử biến động kho',
              icon: Icons.history_rounded,
              child: txsAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (err, stack) => const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('Lỗi tải lịch sử biến động kho'),
                ),
                data: (txs) {
                  if (txs.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.0),
                      child: Center(
                        child: Text(
                          'Chưa có ghi nhận biến động kho nào.',
                          style: TextStyle(fontStyle: FontStyle.italic, color: AppColors.textSecondary),
                        ),
                      ),
                    );
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: txs.length,
                    itemBuilder: (context, index) {
                      final tx = txs[index];
                      final isPositive = tx.quantityDelta > 0;
                      return Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          border: index != txs.length - 1
                              ? const Border(bottom: BorderSide(color: AppColors.border, width: 0.5))
                              : null,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              isPositive ? Icons.add_circle_outline_rounded : Icons.remove_circle_outline_rounded,
                              color: isPositive ? AppColors.success : Colors.redAccent,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${tx.userName ?? "Hệ thống"} ${isPositive ? "bổ sung" : "sử dụng"} ${tx.quantityDelta.abs()} ${medicine.unit ?? ''}',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${tx.notes ?? "Không có ghi chú"} • ${_formatDate(tx.createdAt)} ${_formatTime(tx.createdAt)}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 40),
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
    Color? headerColor,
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
            color: Colors.black.withValues(alpha: 0.01),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: headerColor ?? AppColors.textSecondary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: headerColor ?? AppColors.textPrimary,
                  ),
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

  Widget _buildDetailRow(BuildContext context, IconData icon, String label, String value) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: AppColors.textSecondary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  MedicineModel _emptyMedicine() {
    return const MedicineModel(id: '', name: '', type: MedicineType.otc);
  }

  String _formatMealTiming(MealTiming? timing) {
    switch (timing) {
      case MealTiming.before:
        return 'Trước khi ăn';
      case MealTiming.after:
        return 'Sau khi ăn';
      case MealTiming.withMeal:
        return 'Trong bữa ăn';
      case MealTiming.none:
      default:
        return 'Không yêu cầu';
    }
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String? _formatDate(DateTime? date) {
    if (date == null) return null;
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  void _showEditMedicineDialog(BuildContext context, WidgetRef ref, MedicineModel medicine) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: medicine.name);
    final quantityController = TextEditingController(text: medicine.quantity?.toString() ?? '');
    final unitController = TextEditingController(text: medicine.unit ?? '');
    final dosageController = TextEditingController(text: medicine.dosage ?? '');
    final frequencyController = TextEditingController(text: medicine.frequency ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          title: const Text('Chỉnh sửa thuốc'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Tên thuốc'),
                    validator: (val) => AppValidators.required(val),
                  ),
                  TextFormField(
                    controller: quantityController,
                    decoration: const InputDecoration(labelText: 'Số lượng'),
                    keyboardType: TextInputType.number,
                    validator: (val) => AppValidators.positiveNumber(val, name: 'Số lượng', allowZero: true),
                  ),
                  TextFormField(
                    controller: unitController,
                    decoration: const InputDecoration(labelText: 'Đơn vị'),
                    validator: (val) => AppValidators.required(val),
                  ),
                  TextFormField(
                    controller: dosageController,
                    decoration: const InputDecoration(labelText: 'Liều dùng'),
                    validator: (val) => AppValidators.required(val),
                  ),
                  TextFormField(
                    controller: frequencyController,
                    decoration: const InputDecoration(labelText: 'Tần suất (lần/ngày)'),
                    keyboardType: TextInputType.number,
                    validator: (val) => AppValidators.positiveNumber(val, name: 'Tần suất', allowZero: false),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  final updated = medicine.copyWith(
                    name: nameController.text.trim(),
                    quantity: int.tryParse(quantityController.text),
                    unit: unitController.text.trim(),
                    dosage: dosageController.text.trim(),
                    frequency: frequencyController.text.trim(),
                  );
                  ref.read(medicineListProvider.notifier).updateMedicine(updated);
                  Navigator.pop(context);
                }
              },
              child: const Text('Lưu'),
            ),
          ],
        );
      },
    );
  }
}
