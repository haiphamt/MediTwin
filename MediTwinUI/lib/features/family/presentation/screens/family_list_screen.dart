import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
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
    final nameController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radiusCard)),
          title: const Text('Tạo nhóm gia đình mới', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Tên nhóm gia đình *',
                    hintText: 'VD: Gia đình Lê, Gia đình Nội...',
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Vui lòng nhập tên nhóm gia đình.';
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
              child: const Text('Hủy', style: TextStyle(color: AppColors.textSecondary)),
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
                      content: Text('Đã tạo nhóm gia đình "${newFamily.name}"'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              child: const Text('Tạo mới', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final familyListAsync = ref.watch(familyListProvider);
    final medicineListAsync = ref.watch(medicineListProvider);
    final prescriptionListAsync = ref.watch(prescriptionListProvider);

    return familyListAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stack) => Scaffold(body: _buildError(theme)),
      data: (families) {
        if (families.isEmpty) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Gia đình', style: TextStyle(fontWeight: FontWeight.bold)),
              centerTitle: true,
            ),
            body: _buildEmptyFamilyState(context),
          );
        }

        if (_selectedFamilyId.isEmpty || !families.any((f) => f.id == _selectedFamilyId)) {
          _selectedFamilyId = families.first.id;
        }

        final selectedFamily = families.firstWhere((f) => f.id == _selectedFamilyId, orElse: () => families.first);

        return Scaffold(
          appBar: AppBar(
            title: PopupMenuButton<String>(
              initialValue: _selectedFamilyId,
              position: PopupMenuPosition.under,
              offset: const Offset(0, 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                  Icon(Icons.keyboard_arrow_down_rounded, color: theme.colorScheme.onSurface),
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
                  const PopupMenuItem<String>(
                    value: 'create_new',
                    child: Row(
                      children: [
                        Icon(Icons.add_rounded, size: 20),
                        SizedBox(width: 8),
                        Text('Tạo mới', style: TextStyle(fontWeight: FontWeight.bold)),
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
                tooltip: 'Thông tin gia đình',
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
              await ref.read(prescriptionListProvider.notifier).loadPrescriptions();
            },
            child: medicineListAsync.when(
              data: (medicines) {
                return prescriptionListAsync.when(
                  data: (prescriptions) {
                    final familyMeds = medicines
                        .where((m) => m.familyId == _selectedFamilyId && m.prescriptionId == null)
                        .toList();
                    final familyPrescriptions = prescriptions
                        .where((p) => p.medicines.any((m) => m.familyId == _selectedFamilyId))
                        .toList();
                    return _buildFamilyTab(context, familyMeds, familyPrescriptions);
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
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

    if (familyMeds.isEmpty && familyPrescriptions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.medical_services_outlined, size: 80, color: theme.colorScheme.onSurfaceVariant.withAlpha(128)),
            const SizedBox(height: 24),
            Text(
              'Tủ thuốc gia đình trống',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Chưa có thuốc nào được thêm cho gia đình này.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16).copyWith(bottom: 120),
      children: [
        // Prescriptions Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Đơn thuốc',
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),

            IconButton(
              icon: const Icon(Icons.add_rounded, size: 28, weight: 700),
              color: theme.colorScheme.primary,
              onPressed: () => context.push(
                '/add-prescription',
                extra: {'familyId': _selectedFamilyId},
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (familyPrescriptions.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Center(
              child: Text(
                'Chưa có đơn thuốc gia đình nào',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          ...familyPrescriptions.map((p) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: PrescriptionCard(
              key: ValueKey('family_prescription_${p.id}'),
              prescription: p,
              onMedicineTap: (id) => context.push('/medicine-detail/$id'),
              onTap: () => context.push('/prescription-detail/${p.id}'),
            ),
          )),
        const SizedBox(height: 24),

        // OTC / Shared Medicines Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Thuốc bổ & Không kê đơn',
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_rounded, size: 28, weight: 700),
              color: theme.colorScheme.primary,
              onPressed: () async {
                final newMed = await context.push<MedicineModel>('/add-medicine', extra: {
                  'isForPrescription': false,
                  'familyId': _selectedFamilyId,
                });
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
        if (familyMeds.isEmpty)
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
          ...familyMeds.map((m) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: MedicineCard(
              key: ValueKey('family_medicine_${m.id}'),
              medicine: m,
              onTap: () => context.push('/medicine-detail/${m.id}'),
            ),
          )),
      ],
    );
  }

  Widget _buildEmptyFamilyState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.family_restroom_rounded, size: 80, color: theme.colorScheme.onSurfaceVariant.withAlpha(128)),
          const SizedBox(height: 24),
          Text(
            'Chưa có gia đình nào',
            style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.onSurface),
          ),
          const SizedBox(height: 8),
          Text(
            'Hãy tạo gia đình để quản lý sức khỏe cùng nhau.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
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
            onPressed: () {
              ref.invalidate(familyListProvider);
              ref.read(medicineListProvider.notifier).loadMedicines();
            },
            child: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }
}
