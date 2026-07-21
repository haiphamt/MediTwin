import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../providers/medicine_list_provider.dart';
import '../widgets/medicine_card.dart';
import '../widgets/prescription_card.dart';

enum CabinetTab { personal, family }

class MedicineListScreen extends ConsumerStatefulWidget {
  const MedicineListScreen({super.key});

  @override
  ConsumerState<MedicineListScreen> createState() => _MedicineListScreenState();
}

class _MedicineListScreenState extends ConsumerState<MedicineListScreen> {
  CabinetTab _selectedTab = CabinetTab.personal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final medicineListAsync = ref.watch(medicineListProvider);
    final prescriptionListAsync = ref.watch(prescriptionListProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text('Tá»§ thuá»‘c', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
        backgroundColor: theme.colorScheme.surface,
        scrolledUnderElevation: 0,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: SegmentedButton<CabinetTab>(
              segments: const [
                ButtonSegment(
                  value: CabinetTab.personal,
                  label: Text('CÃ¡ nhÃ¢n'),
                  icon: Icon(Icons.person_outline_rounded),
                ),
                ButtonSegment(
                  value: CabinetTab.family,
                  label: Text('Gia Ä‘Ã¬nh'),
                  icon: Icon(Icons.family_restroom_rounded),
                ),
              ],
              selected: {_selectedTab},
              onSelectionChanged: (Set<CabinetTab> newSelection) {
                setState(() {
                  _selectedTab = newSelection.first;
                });
              },
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith<Color>(
                  (Set<WidgetState> states) {
                    if (states.contains(WidgetState.selected)) {
                      return theme.colorScheme.primary;
                    }
                    return theme.colorScheme.surface;
                  },
                ),
                foregroundColor: WidgetStateProperty.resolveWith<Color>(
                  (Set<WidgetState> states) {
                    if (states.contains(WidgetState.selected)) {
                      return theme.colorScheme.onPrimary;
                    }
                    return theme.colorScheme.onSurface;
                  },
                ),
                iconColor: WidgetStateProperty.resolveWith<Color>(
                  (Set<WidgetState> states) {
                    if (states.contains(WidgetState.selected)) {
                      return theme.colorScheme.onPrimary;
                    }
                    return theme.colorScheme.onSurface;
                  },
                ),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.read(medicineListProvider.notifier).loadMedicines(),
              child: medicineListAsync.when(
                data: (medicines) {
                  return prescriptionListAsync.when(
                    data: (prescriptions) {
                      if (_selectedTab == CabinetTab.personal) {
                        final personalMeds = medicines.where((m) => m.familyId == null && m.prescriptionId == null).toList();
                        return _buildPersonalTab(context, personalMeds, prescriptions);
                      } else {
                        final familyMeds = medicines.where((m) => m.familyId != null).toList();
                        return _buildFamilyTab(context, familyMeds);
                      }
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/add-medicine'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('ThÃªm thuá»‘c'),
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
          Text('ÄÃ£ xáº£y ra lá»—i khi táº£i dá»¯ liá»‡u', style: theme.textTheme.titleMedium),
          TextButton(
            onPressed: () => ref.read(medicineListProvider.notifier).loadMedicines(),
            child: const Text('Thá»­ láº¡i'),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalTab(BuildContext context, List personalMeds, List prescriptions) {
    final theme = Theme.of(context);
    
    if (personalMeds.isEmpty && prescriptions.isEmpty) {
      return _buildEmptyState(context);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (prescriptions.isNotEmpty) ...[
          Text(
            'ÄÆ¡n thuá»‘c Ä‘ang uá»‘ng',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...prescriptions.map((p) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: PrescriptionCard(
              key: ValueKey('prescription_${p.id}'),
              prescription: p,
              onMedicineTap: (id) => context.push('/medicine-detail/$id'),
            ),
          )),
          const SizedBox(height: 24),
        ],
        
        if (personalMeds.isNotEmpty) ...[
          Text(
            'Thuá»‘c bá»• & KhÃ´ng kÃª Ä‘Æ¡n',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...personalMeds.map((m) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: MedicineCard(
              key: ValueKey('medicine_${m.id}'),
              medicine: m,
              onTap: () => context.push('/medicine-detail/${m.id}'),
            ),
          )),
        ],
      ],
    );
  }

  Widget _buildFamilyTab(BuildContext context, List familyMeds) {
    final theme = Theme.of(context);

    if (familyMeds.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.medical_services_outlined, size: 80, color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5)),
            const SizedBox(height: 24),
            Text(
              'Tá»§ thuá»‘c gia Ä‘Ã¬nh trá»‘ng',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'ChÆ°a cÃ³ thuá»‘c dÃ¹ng chung nÃ o Ä‘Æ°á»£c thÃªm.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Thuá»‘c dÃ¹ng chung',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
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

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.medication_rounded, size: 80, color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5)),
          const SizedBox(height: 24),
          Text(
            'Tá»§ thuá»‘c trá»‘ng',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'ChÆ°a cÃ³ loáº¡i thuá»‘c nÃ o Ä‘Æ°á»£c thÃªm vÃ o.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
