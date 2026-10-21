import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../medicine/presentation/providers/medicine_list_provider.dart';
import '../../../medicine/domain/models/medicine_model.dart';
import '../../../medicine/presentation/widgets/medicine_card.dart';
import '../../../medicine/presentation/widgets/prescription_card.dart';
import '../widgets/health_dropdown_menu.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../l10n/app_localizations.dart';

class MedicineCabinetView extends ConsumerStatefulWidget {
  final ValueChanged<HealthViewType>? onSwitchView;
  final String? familyId;

  const MedicineCabinetView({super.key, this.onSwitchView, this.familyId});

  @override
  ConsumerState<MedicineCabinetView> createState() =>
      _MedicineCabinetViewState();
}

class _MedicineCabinetViewState extends ConsumerState<MedicineCabinetView> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final medicineListAsync = ref.watch(medicineListProvider);
    final prescriptionListAsync = ref.watch(prescriptionListProvider);
    final isFamilyView = widget.familyId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isFamilyView
              ? (l10n?.sharedCabinetTitle ?? 'Tủ thuốc chung')
              : (l10n?.cabinetTitle ?? 'Tủ thuốc & Đơn thuốc'),
        ),
        centerTitle: true,
        automaticallyImplyLeading: isFamilyView,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.add_rounded, size: 28),
            tooltip: 'Thêm thuốc hoặc đơn thuốc',
            onSelected: (value) async {
              if (value == 'medicine') {
                final newMed = await context.push<MedicineModel>(
                  '/add-medicine',
                  extra: {
                    'isForPrescription': false,
                    'familyId': widget.familyId,
                  },
                );
                if (newMed != null) {
                  try {
                    await ref
                        .read(medicineListProvider.notifier)
                        .addMedicine(newMed);
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Chưa thêm được thuốc: $e')),
                      );
                    }
                  }
                }
              } else if (value == 'prescription') {
                context.push(
                  '/add-prescription',
                  extra: isFamilyView ? {'familyId': widget.familyId} : null,
                );
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'medicine',
                child: Row(
                  children: [
                    Icon(Icons.medication_rounded, size: 20, color: AppColors.primary),
                    SizedBox(width: 12),
                    Text('Thêm thuốc mới'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'prescription',
                child: Row(
                  children: [
                    Icon(Icons.receipt_long_rounded, size: 20, color: AppColors.primary),
                    SizedBox(width: 12),
                    Text('Thêm đơn thuốc'),
                  ],
                ),
              ),
            ],
          ),
          if (widget.onSwitchView != null) ...[
            HealthDropdownMenu(
              currentView: HealthViewType.medicine,
              onSelected: widget.onSwitchView!,
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'create_schedule_fab',
        onPressed: () => context.push('/create-schedule'),
        icon: const Icon(
          Icons.alarm_add_rounded,
          color: Colors.white,
          size: 20,
        ),
        label: Text(
          l10n?.createScheduleAction ?? 'Tạo lịch uống thuốc',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.2,
          ),
        ),
        backgroundColor: AppColors.primary,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(medicineListProvider.notifier).loadMedicines(),
              child: medicineListAsync.when(
                data: (medicines) {
                  return prescriptionListAsync.when(
                    data: (prescriptions) {
                      final currentUser = ref.watch(userProvider);
                      final meds = isFamilyView
                          ? medicines
                                .where(
                                  (m) =>
                                      m.familyId == widget.familyId &&
                                      m.prescriptionId == null,
                                )
                                .toList()
                          : medicines
                                .where(
                                  (m) =>
                                      m.familyId == null &&
                                      m.prescriptionId == null &&
                                      (m.ownerName == null ||
                                          m.ownerName == 'Nguyễn Văn A' ||
                                          m.ownerName == currentUser?.fullName),
                                )
                                .toList();

                      final familyPrescriptions = isFamilyView
                          ? prescriptions
                                .where(
                                  (p) => p.medicines.any(
                                    (m) => m.familyId == widget.familyId,
                                  ),
                                )
                                .toList()
                          : prescriptions
                                .where(
                                  (p) =>
                                      p.medicines.every(
                                        (m) => m.familyId == null,
                                      ) &&
                                      (p.ownerName == null ||
                                          p.ownerName == 'Nguyễn Văn A' ||
                                          p.ownerName == currentUser?.fullName),
                                )
                                .toList();

                      return _buildPersonalTab(
                        context,
                        meds,
                        familyPrescriptions,
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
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
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 48,
            color: theme.colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            l10n?.errorLoadingData ?? 'Đã xảy ra lỗi khi tải dữ liệu',
            style: theme.textTheme.titleMedium,
          ),
          TextButton(
            onPressed: () =>
                ref.read(medicineListProvider.notifier).loadMedicines(),
            child: Text(l10n?.retry ?? 'Thử lại'),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalTab(
    BuildContext context,
    List personalMeds,
    List prescriptions,
  ) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isFamily = widget.familyId != null;

    return ListView(
      padding: const EdgeInsets.all(16).copyWith(bottom: 120),
      children: [
        // ── Prescription Section Header ──
        Row(
          children: [
            Expanded(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l10n?.prescriptionsTitle ?? 'Đơn thuốc',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${prescriptions.length}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_rounded, size: 28, weight: 700),
              color: AppColors.primary,
              onPressed: () => context.push(
                '/add-prescription',
                extra: isFamily ? {'familyId': widget.familyId} : null,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (prescriptions.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 36,
                    color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n?.emptyPrescriptions ?? 'Chưa có đơn thuốc nào',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => context.push(
                      '/add-prescription',
                      extra: isFamily ? {'familyId': widget.familyId} : null,
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Thêm đơn thuốc'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ...prescriptions.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: PrescriptionCard(
                key: ValueKey('prescription_${p.id}'),
                prescription: p,
                onMedicineTap: (id) => context.push('/medicine-detail/$id'),
                onTap: () => context.push('/prescription-detail/${p.id}'),
              ),
            ),
          ),
        const SizedBox(height: 24),

        // ── OTC Section Header ──
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      l10n?.otcMedicinesTitle ?? 'Thuốc không kê đơn',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${personalMeds.length}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_rounded, size: 28, weight: 700),
              color: AppColors.primary,
              onPressed: () async {
                final newMed = await context.push<MedicineModel>(
                  '/add-medicine',
                  extra: {
                    'isForPrescription': false,
                    'familyId': widget.familyId,
                  },
                );
                if (newMed != null) {
                  try {
                    await ref
                        .read(medicineListProvider.notifier)
                        .addMedicine(newMed);
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Chưa thêm được thuốc: $e')),
                      );
                    }
                  }
                }
              },
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (personalMeds.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.medication_outlined,
                    size: 36,
                    color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n?.emptyCabinetDesc ?? 'Chưa có thuốc không kê đơn nào',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final newMed = await context.push<MedicineModel>(
                        '/add-medicine',
                        extra: {
                          'isForPrescription': false,
                          'familyId': widget.familyId,
                        },
                      );
                      if (newMed != null) {
                        try {
                          await ref
                              .read(medicineListProvider.notifier)
                              .addMedicine(newMed);
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Chưa thêm được thuốc: $e')),
                            );
                          }
                        }
                      }
                    },
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Thêm thuốc mới'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ...personalMeds.map(
            (m) => Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: MedicineCard(
                key: ValueKey('medicine_${m.id}'),
                medicine: m,
                onTap: () => context.push('/medicine-detail/${m.id}'),
              ),
            ),
          ),
      ],
    );
  }
}
