import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/shared_widgets/app_chip.dart';
import '../../domain/models/medicine_model.dart';
import '../providers/add_medicine_form_provider.dart';

class MedicineTypeSection extends ConsumerWidget {
  const MedicineTypeSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final formState = ref.watch(addMedicineFormProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16.0, top: 8.0),
          child: Text(
            'Loáº¡i thuá»‘c',
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              AppChoiceChip(
                label: 'Theo Ä‘Æ¡n',
                isSelected: formState.selectedType == MedicineType.prescription,
                onSelected: (selected) {
                  if (selected) {
                    ref.read(addMedicineFormProvider.notifier).setType(MedicineType.prescription);
                  }
                },
              ),
              const SizedBox(width: 8),
              AppChoiceChip(
                label: 'KhÃ´ng kÃª Ä‘Æ¡n',
                isSelected: formState.selectedType == MedicineType.otc,
                onSelected: (selected) {
                  if (selected) {
                    ref.read(addMedicineFormProvider.notifier).setType(MedicineType.otc);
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
