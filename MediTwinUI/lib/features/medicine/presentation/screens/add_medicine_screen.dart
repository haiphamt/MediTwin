import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/shared_widgets/primary_button.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/models/medicine_model.dart';
import '../providers/add_medicine_form_provider.dart';
import '../widgets/medicine_info_section.dart';
import '../widgets/medicine_type_section.dart';
import '../widgets/reminder_section.dart';

class AddMedicineScreen extends ConsumerWidget {
  final bool isAddingToPrescription;
  final String? familyId;
  final _formKey = GlobalKey<FormState>();

  AddMedicineScreen({
    super.key,
    this.isAddingToPrescription = false,
    this.familyId,
  });

  void _save(BuildContext context, WidgetRef ref) {
    if (!_formKey.currentState!.validate()) return;
    
    final formState = ref.read(addMedicineFormProvider);
    final formNotifier = ref.read(addMedicineFormProvider.notifier);
    
    if (!formNotifier.validate(isAddingToPrescription)) {
      return;
    }

    final String prescriptionId = DateTime.now().millisecondsSinceEpoch.toString();
    
    final medicine = MedicineModel(
      id: '${prescriptionId}_0',
      name: formState.isUnknownName ? 'Thuốc không rõ tên' : formNotifier.nameController.text.trim(),
      type: formState.selectedType,
      prescriptionId: (!isAddingToPrescription && formState.selectedType == MedicineType.prescription) ? formNotifier.prescriptionNameController.text.trim() : null,
      familyId: familyId,
      quantity: int.tryParse(formNotifier.quantityController.text),
      unit: formNotifier.unitController.text.trim(),
      dosage: formNotifier.dosageController.text.trim(),
      frequency: formNotifier.frequencyController.text.trim(),
      duration: formState.useDateRange ? null : int.tryParse(formNotifier.durationController.text),
      startDate: formState.useDateRange ? formState.startDate : null,
      endDate: formState.useDateRange ? formState.endDate : null,
      isUnknownName: formState.isUnknownName,
      shape: formState.isUnknownName ? formState.shape : null,
      colorHex: formState.isUnknownName ? '#${formState.color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}' : null,
      photoPath: formState.isUnknownName ? formState.imageFile?.path : null,
      mealTiming: formState.remindersEnabled ? formState.mealTiming : null,
      reminderTimes: formState.remindersEnabled 
          ? formState.reminderTimes.map((t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}').toList() 
          : null,
    );

    context.pop(medicine);
  }

  Widget _buildCardSection({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final formState = ref.watch(addMedicineFormProvider);
    final formNotifier = ref.read(addMedicineFormProvider.notifier);
    
    // Auto validate state based on riverpod changes
    final isValid = formNotifier.validate(isAddingToPrescription);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thêm thuốc', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
        scrolledUnderElevation: 0,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!isAddingToPrescription) ...[
                        _buildCardSection(child: const MedicineTypeSection()),
                        const SizedBox(height: 32),
                      ],

                      _buildCardSection(child: MedicineInfoSection(isAddingToPrescription: isAddingToPrescription)),
                      const SizedBox(height: 32),
                      _buildCardSection(child: const ReminderSection()),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
              // Sticky Bottom Save Button
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border, width: 1)),
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: PrimaryButton(
                    text: 'Lưu thuốc',
                    onPressed: isValid ? () => _save(context, ref) : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
