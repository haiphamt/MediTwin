import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';

import '../../domain/models/medicine_model.dart';
import '../providers/medicine_list_provider.dart';


class MedicineDetailScreen extends ConsumerWidget {
  final String medicineId;

  const MedicineDetailScreen({
    super.key,
    required this.medicineId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final listAsync = ref.watch(medicineListProvider);
    
    final medicine = listAsync.value?.firstWhere((m) => m.id == medicineId, orElse: () => _emptyMedicine());

    if (medicine == null || medicine.id.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('KhÃ´ng tÃ¬m tháº¥y thuá»‘c')),
      );
    }

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text('Chi tiáº¿t thuá»‘c'),
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
            onPressed: () {
              ref.read(medicineListProvider.notifier).loadMedicines(); // Mock delete
              context.pop();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withOpacity(0.5),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  Icon(Icons.medication_rounded, size: 80, color: theme.colorScheme.primary),
                  const SizedBox(height: 16),
                  Text(
                    medicine.name,
                    style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    medicine.type == MedicineType.prescription ? 'Thuá»‘c theo Ä‘Æ¡n' : 'Thuá»‘c khÃ´ng kÃª Ä‘Æ¡n',
                    style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildInfoRow(context, Icons.inventory_2_outlined, 'CÃ²n láº¡i', '${medicine.quantity ?? 0} ${medicine.unit ?? ''}'),
            const SizedBox(height: 16),
            _buildInfoRow(context, Icons.info_outline_rounded, 'Liá»u dÃ¹ng', '${medicine.dosage ?? ''} - ${medicine.frequency ?? ''} láº§n/ngÃ y'),
            if (medicine.reminderTimes != null && medicine.reminderTimes!.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildInfoRow(context, Icons.access_time_rounded, 'Nháº¯c nhá»Ÿ', medicine.reminderTimes!.join(', ')),
            ],
            if (medicine.mealTiming != null) ...[
              const SizedBox(height: 16),
              _buildInfoRow(context, Icons.restaurant_rounded, 'Thá»i Ä‘iá»ƒm uá»‘ng', _formatMealTiming(medicine.mealTiming)),
            ],
            if (medicine.startDate != null) ...[
              const SizedBox(height: 16),
              _buildInfoRow(
                context, 
                Icons.calendar_month_rounded, 
                'Thá»i gian Ä‘iá»u trá»‹', 
                '${_formatDate(medicine.startDate)} - ${_formatDate(medicine.endDate) ?? "ChÆ°a xÃ¡c Ä‘á»‹nh"}',
              ),
            ],
            if (medicine.indication != null && medicine.indication!.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildInfoRow(context, Icons.medical_services_outlined, 'CÃ´ng dá»¥ng', medicine.indication!),
            ],
            if (medicine.note != null && medicine.note!.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildInfoRow(context, Icons.notes_rounded, 'Ghi chÃº', medicine.note!),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String label, String value) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.onSurface.withOpacity(0.04),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: theme.colorScheme.primary),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 4),
            Text(value, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          ],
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
        return 'TrÆ°á»›c khi Äƒn';
      case MealTiming.after:
        return 'Sau khi Äƒn';
      case MealTiming.withMeal:
        return 'Trong bá»¯a Äƒn';
      case MealTiming.none:
      default:
        return 'KhÃ´ng yÃªu cáº§u';
    }
  }

  String? _formatDate(DateTime? date) {
    if (date == null) return null;
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
