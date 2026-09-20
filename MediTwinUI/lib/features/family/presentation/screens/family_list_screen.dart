import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/shared_widgets/app_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../medicine/presentation/providers/medicine_list_provider.dart';
import '../../../medicine/domain/models/medicine_model.dart';
import '../../../medicine/domain/models/prescription_model.dart';
import '../../../medicine/presentation/widgets/medicine_card.dart';
import '../../../medicine/presentation/widgets/prescription_card.dart';
import '../providers/family_provider.dart';
import '../../domain/models/family_model.dart';

class FamilyListScreen extends ConsumerStatefulWidget {
  const FamilyListScreen({super.key});

  @override
  ConsumerState<FamilyListScreen> createState() => _FamilyListScreenState();
}

class _FamilyListScreenState extends ConsumerState<FamilyListScreen> {
  String _selectedFamilyId = '';

  void _showCreateFamilyDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final nameController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusCard),
          ),
          title: Text(
            l10n?.familyTitle ?? 'Tạo nhóm gia đình mới',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(
                  controller: nameController,
                  label: l10n?.familyTitle ?? "Tên nhóm gia đình",
                  isRequired: true,
                  hintText: 'VD: Gia đình Lê, Gia đình Nội...',
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return l10n?.valRequired ??
                          'Vui lòng nhập tên nhóm gia đình.';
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
              child: Text(
                l10n?.cancel ?? 'Hủy',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final newFamily = FamilyModel(
                  id: 'f_${DateTime.now().millisecondsSinceEpoch}',
                  name: nameController.text.trim(),
                  memberCount: 1,
                  role: 'Owner',
                );

                await ref.read(familyRepositoryProvider).addFamily(newFamily);
                ref.invalidate(familyListProvider);

                if (context.mounted) {
                  Navigator.pop(context);
                  setState(() {
                    _selectedFamilyId = newFamily.id;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${l10n?.success ?? "Đã tạo nhóm gia đình"} "${newFamily.name}"',
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              child: Text(
                l10n?.create ?? 'Tạo mới',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final familyListAsync = ref.watch(familyListProvider);
    final medicineListAsync = ref.watch(medicineListProvider);
    final prescriptionListAsync = ref.watch(prescriptionListProvider);

    return familyListAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stack) => Scaffold(body: _buildError(theme)),
      data: (families) {
        if (families.isEmpty) {
          return Scaffold(
            appBar: AppBar(
              title: Text(
                l10n?.familyTitle ?? 'Gia đình',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              centerTitle: true,
            ),
            body: _buildEmptyFamilyState(context),
          );
        }

        if (_selectedFamilyId.isEmpty ||
            !families.any((f) => f.id == _selectedFamilyId)) {
          _selectedFamilyId = families.first.id;
        }

        final selectedFamily = families.firstWhere(
          (f) => f.id == _selectedFamilyId,
          orElse: () => families.first,
        );

        return Scaffold(
          appBar: AppBar(
            title: PopupMenuButton<String>(
              initialValue: _selectedFamilyId,
              position: PopupMenuPosition.under,
              offset: const Offset(0, 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      selectedFamily.name,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: theme.colorScheme.onSurface,
                  ),
                ],
              ),
              itemBuilder: (context) {
                final items = families.map((family) {
                  return PopupMenuItem<String>(
                    value: family.id,
                    child: Text(family.name),
                  );
                }).toList();

                items.add(
                  PopupMenuItem<String>(
                    value: 'create_new',
                    child: Row(
                      children: [
                        const Icon(Icons.add_rounded, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          l10n?.create ?? 'Tạo mới',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                );

                return items;
              },
              onSelected: (String newValue) {
                if (newValue == 'create_new') {
                  _showCreateFamilyDialog(context);
                  return;
                }
                setState(() {
                  _selectedFamilyId = newValue;
                });
              },
            ),
            centerTitle: true,
            scrolledUnderElevation: 0,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.info_outline_rounded),
                tooltip: l10n?.familyTitle ?? 'Thông tin gia đình',
                onPressed: () {
                  context.push('/family-detail/$_selectedFamilyId');
                },
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(familyListProvider);
              await ref.read(medicineListProvider.notifier).loadMedicines();
              await ref
                  .read(prescriptionListProvider.notifier)
                  .loadPrescriptions();
            },
            child: medicineListAsync.when(
              data: (medicines) {
                return prescriptionListAsync.when(
                  data: (prescriptions) {
                    final familyMeds = medicines
                        .where(
                          (m) =>
                              m.familyId == _selectedFamilyId &&
                              m.prescriptionId == null,
                        )
                        .toList();
                    final familyPrescriptions = prescriptions
                        .where(
                          (p) => p.medicines.any(
                            (m) => m.familyId == _selectedFamilyId,
                          ),
                        )
                        .toList();
                    return _buildFamilyTab(
                      context,
                      familyMeds,
                      familyPrescriptions,
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stack) => _buildError(theme),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => _buildError(theme),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFamilyTab(
    BuildContext context,
    List<MedicineModel> familyMeds,
    List<PrescriptionModel> familyPrescriptions,
  ) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    if (familyMeds.isEmpty && familyPrescriptions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.medical_services_outlined,
              size: 80,
              color: theme.colorScheme.onSurfaceVariant.withAlpha(128),
            ),
            const SizedBox(height: 24),
            Text(
              l10n?.emptyCabinetTitle ?? 'Tủ thuốc gia đình trống',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              l10n?.emptyCabinetDesc ??
                  'Chưa có thuốc nào được thêm cho gia đình này.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                context.push('/shared-cabinet?familyId=$_selectedFamilyId');
              },
              icon: const Icon(Icons.medication_rounded),
              label: Text(l10n?.sharedCabinetTitle ?? 'Mở tủ thuốc chung'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      );
    }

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
                      '${familyPrescriptions.length}',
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
                extra: {'familyId': _selectedFamilyId},
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (familyPrescriptions.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Center(
              child: Text(
                l10n?.emptyPrescriptions ?? 'Chưa có đơn thuốc nào',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          ...familyPrescriptions.map(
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
        const SizedBox(height: 16),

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
                      '${familyMeds.length}',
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
                    'familyId': _selectedFamilyId,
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
        const SizedBox(height: 8),
        if (familyMeds.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Center(
              child: Text(
                l10n?.emptyCabinetDesc ?? 'Chưa có thuốc không kê đơn nào',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          ...familyMeds.map(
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

  Widget _buildEmptyFamilyState(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.family_restroom_rounded,
              size: 80,
              color: theme.colorScheme.onSurfaceVariant.withAlpha(128),
            ),
            const SizedBox(height: 24),
            Text(
              l10n?.emptyFamilyTitle ?? 'Chưa tham gia gia đình nào',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              l10n?.emptyFamilyDesc ??
                  'Tạo hoặc tham gia nhóm gia đình để chia sẻ tủ thuốc và theo dõi sức khỏe người thân.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _showCreateFamilyDialog(context),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n?.addFamily ?? 'Tạo nhóm gia đình'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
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
            onPressed: () => ref.invalidate(familyListProvider),
            child: Text(l10n?.retry ?? 'Thử lại'),
          ),
        ],
      ),
    );
  }
}
