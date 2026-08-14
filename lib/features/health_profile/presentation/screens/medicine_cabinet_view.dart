import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../medicine/presentation/providers/medicine_list_provider.dart';
import '../../../medicine/domain/models/medicine_model.dart';
import '../../../medicine/presentation/widgets/medicine_card.dart';
import '../../../medicine/presentation/widgets/prescription_card.dart';
import '../widgets/health_dropdown_menu.dart';


class MedicineCabinetView extends ConsumerStatefulWidget {
  final ValueChanged<HealthViewType>? onSwitchView;
  final String? familyId;

  const MedicineCabinetView({super.key, this.onSwitchView, this.familyId});

  @override
  ConsumerState<MedicineCabinetView> createState() => _MedicineCabinetViewState();
}

class _MedicineCabinetViewState extends ConsumerState<MedicineCabinetView> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final medicineListAsync = ref.watch(medicineListProvider);
    final prescriptionListAsync = ref.watch(prescriptionListProvider);
    final isFamilyView = widget.familyId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isFamilyView ? 'Tủ thuốc chung' : 'Tủ thuốc & Đơn thuốc'),
        centerTitle: true,
        automaticallyImplyLeading: isFamilyView,
        actions: [
          if (widget.onSwitchView != null) ...[
            HealthDropdownMenu(
              currentView: HealthViewType.medicine,
              onSelected: widget.onSwitchView!,
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.read(medicineListProvider.notifier).loadMedicines(),
              child: medicineListAsync.when(
                data: (medicines) {
                  return prescriptionListAsync.when(
                    data: (prescriptions) {
                      final meds = isFamilyView
                          ? medicines.where((m) => m.familyId == widget.familyId && m.prescriptionId == null).toList()
                          : medicines.where((m) => m.familyId == null && m.prescriptionId == null).toList();

                      final familyPrescriptions = isFamilyView
                          ? prescriptions.where((p) => p.medicines.any((m) => m.familyId == widget.familyId)).toList()
                          : prescriptions.where((p) => p.medicines.every((m) => m.familyId == null)).toList();

                      return _buildPersonalTab(context, meds, familyPrescriptions);
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => _buildError(theme),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => _buildError(theme),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline_rounded, size: 48, color: theme.colorScheme.error),
          const SizedBox(height: 16),
          Text('Đã xảy ra lỗi khi tải dữ liệu', style: theme.textTheme.titleMedium),
          TextButton(
            onPressed: () => ref.read(medicineListProvider.notifier).loadMedicines(),
            child: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalTab(BuildContext context, List personalMeds, List prescriptions) {
    final theme = Theme.of(context);
    final isFamily = widget.familyId != null;
    
    if (personalMeds.isEmpty && prescriptions.isEmpty) {
      return _buildEmptyState(context);
    }

    return ListView(
      padding: const EdgeInsets.all(16).copyWith(bottom: 120),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'Đơn thuốc',
                style: theme.textTheme.titleLarge,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_rounded, size: 28, weight: 700),
              color: theme.colorScheme.primary,
              onPressed: () => context.push(
                '/add-prescription',
                extra: isFamily ? {'familyId': widget.familyId} : null,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (prescriptions.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Center(
              child: Text(
                'Chưa có đơn thuốc nào',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          ...prescriptions.map((p) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: PrescriptionCard(
              key: ValueKey('prescription_${p.id}'),
              prescription: p,
              onMedicineTap: (id) => context.push('/medicine-detail/$id'),
              onTap: () => context.push('/prescription-detail/${p.id}'),
            ),
          )),
        const SizedBox(height: 24),
        
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'Thuốc bổ & Không kê đơn',
                style: theme.textTheme.titleLarge,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_rounded, size: 28, weight: 700),
              color: theme.colorScheme.primary,
              onPressed: () async {
                final newMed = await context.push<MedicineModel>(
                  '/add-medicine',
                  extra: {
                    'isForPrescription': false,
                    'familyId': widget.familyId,
                  },
                );
                if (newMed != null) {
                  ref.read(medicineListProvider.notifier).addMedicine(newMed);
                }
              },
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (personalMeds.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Center(
              child: Text(
                'Chưa có thuốc không kê đơn nào',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          ...personalMeds.map((m) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: MedicineCard(
              key: ValueKey('medicine_${m.id}'),
              medicine: m,
              onTap: () => context.push('/medicine-detail/${m.id}'),
            ),
          )),
      ],
    );
  }


  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.medication_rounded, size: 80, color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5)),
          const SizedBox(height: 24),
          Text(
            'Tủ thuốc trống',
            style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Chưa có loại thuốc nào được thêm vào.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
