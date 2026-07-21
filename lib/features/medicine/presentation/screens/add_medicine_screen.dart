import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/shared_widgets/primary_button.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/medicine_model.dart';
import '../providers/add_medicine_form_provider.dart';
import '../widgets/medicine_info_section.dart';
import '../widgets/medicine_type_section.dart';
import '../widgets/reminder_section.dart';

class AddMedicineScreen extends ConsumerWidget {
  final bool isAddingToPrescription;
  final _formKey = GlobalKey<FormState>();

  AddMedicineScreen({
    super.key,
    this.isAddingToPrescription = false,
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
      name: formState.isUnknownName ? 'Thuá»‘c khÃ´ng rÃµ tÃªn' : formNotifier.nameController.text.trim(),
      type: formState.selectedType,
      prescriptionId: (!isAddingToPrescription && formState.selectedType == MedicineType.prescription) ? formNotifier.prescriptionNameController.text.trim() : null,
      quantity: int.tryParse(formNotifier.quantityController.text),
      unit: formNotifier.unitController.text.trim(),
      dosage: formNotifier.dosageController.text.trim(),
      frequency: formNotifier.frequencyController.text.trim(),
      duration: formState.useDateRange ? null : int.tryParse(formNotifier.durationController.text),
      startDate: formState.useDateRange ? formState.startDate : null,
      endDate: formState.useDateRange ? formState.endDate : null,
      isUnknownName: formState.isUnknownName,
      shape: formState.isUnknownName ? formState.shape : null,
      colorHex: formState.isUnknownName ? '#${formState.color.value.toRadixString(16).padLeft(8, '0').substring(2)}' : null,
      photoPath: formState.isUnknownName ? formState.imageFile?.path : null,
      mealTiming: formState.remindersEnabled ? formState.mealTiming : null,
      reminderTimes: formState.remindersEnabled 
          ? formState.reminderTimes.map((t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}').toList() 
          : null,
    );

    context.pop(medicine);
  }

  void _scanPrescription(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('TÃ­nh nÄƒng quÃ©t Ä‘Æ¡n thuá»‘c (OCR) sáº¯p ra máº¯t')),
    );
  }

  Widget _buildScanPrescriptionButton(BuildContext context, ThemeData theme) {
    return GestureDetector(
      onTap: () => _scanPrescription(context),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withAlpha(5),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6).withAlpha(15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.document_scanner_rounded, color: Color(0xFF8B5CF6), size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'QuÃ©t Ä‘Æ¡n thuá»‘c (OCR)',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tá»± Ä‘á»™ng Ä‘iá»n thÃ´ng tin báº±ng AI',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardSection({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withAlpha(5),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: child,
        ),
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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('ThÃªm thuá»‘c', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
        backgroundColor: AppColors.background,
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
                      
                      if (!isAddingToPrescription && formState.selectedType == MedicineType.prescription) ...[
                        _buildScanPrescriptionButton(context, theme),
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
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.textPrimary.withAlpha(10),
                      offset: const Offset(0, -4),
                      blurRadius: 24,
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: PrimaryButton(
                    text: 'LÆ°u thuá»‘c',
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
