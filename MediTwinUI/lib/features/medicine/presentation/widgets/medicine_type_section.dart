import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/shared_widgets/app_chip.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/models/medicine_model.dart';
import '../providers/add_medicine_form_provider.dart';

class MedicineTypeSection extends ConsumerWidget {
  const MedicineTypeSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final formState = ref.watch(addMedicineFormProvider);
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16.0, top: 4.0),
          child: Text(
            l10n?.medicineType ?? 'Loại thuốc',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              AppChoiceChip(
                icon: Icons.receipt_long_rounded,
                label: l10n?.typePrescription ?? 'Theo đơn',
                isSelected: formState.selectedType == MedicineType.prescription,
                onSelected: (selected) {
                  if (selected) {
                    ref
                        .read(addMedicineFormProvider.notifier)
                        .setType(MedicineType.prescription);
                  }
                },
              ),
              const SizedBox(width: 8),
              AppChoiceChip(
                icon: Icons.healing_rounded,
                label: l10n?.typeOTC ?? 'Không kê đơn',
                isSelected: formState.selectedType == MedicineType.otc,
                onSelected: (selected) {
                  if (selected) {
                    ref
                        .read(addMedicineFormProvider.notifier)
                        .setType(MedicineType.otc);
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
