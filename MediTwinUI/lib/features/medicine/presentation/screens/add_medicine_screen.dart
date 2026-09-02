import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/shared_widgets/primary_button.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/models/medicine_model.dart';
import '../providers/add_medicine_form_provider.dart';
import '../widgets/medicine_info_section.dart';
import '../widgets/reminder_section.dart';

class AddMedicineScreen extends ConsumerStatefulWidget {
  final bool isAddingToPrescription;
  final String? familyId;

  const AddMedicineScreen({
    super.key,
    this.isAddingToPrescription = false,
    this.familyId,
  });

  @override
  ConsumerState<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends ConsumerState<AddMedicineScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Pre-configure the form provider's type when entering
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(addMedicineFormProvider.notifier)
          .setType(
            widget.isAddingToPrescription
                ? MedicineType.prescription
                : MedicineType.otc,
          );
    });
  }

  void _save(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);

    final formState = ref.read(addMedicineFormProvider);
    final formNotifier = ref.read(addMedicineFormProvider.notifier);

    if (!formNotifier.validate(widget.isAddingToPrescription)) {
      return;
    }

    final String prescriptionId = DateTime.now().millisecondsSinceEpoch
        .toString();

    final medicine = MedicineModel(
      id: '${prescriptionId}_0',
      name: formState.isUnknownName
          ? (l10n?.unknownDrugName ?? 'Thuốc không rõ tên')
          : formNotifier.nameController.text.trim(),
      type: formState.selectedType,
      prescriptionId:
          (!widget.isAddingToPrescription &&
              formState.selectedType == MedicineType.prescription)
          ? formNotifier.prescriptionNameController.text.trim()
          : null,
      familyId: widget.familyId,
      quantity: int.tryParse(formNotifier.quantityController.text),
      unit: formNotifier.unitController.text.trim(),
      dosage: formNotifier.dosageController.text.trim(),
      frequency: formNotifier.frequencyController.text.trim(),
      duration: formState.useDateRange
          ? null
          : int.tryParse(formNotifier.durationController.text),
      startDate: formState.useDateRange ? formState.startDate : null,
      endDate: formState.useDateRange ? formState.endDate : null,
      isUnknownName: formState.isUnknownName,
      shape: formState.isUnknownName ? formState.shape : null,
      colorHex: formState.isUnknownName
          ? '#${formState.color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}'
          : null,
      photoPath: formState.isUnknownName ? formState.imageFile?.path : null,
      mealTiming: formState.remindersEnabled ? formState.mealTiming : null,
      reminderTimes: formState.remindersEnabled
          ? formState.reminderTimes
                .map(
                  (t) =>
                      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}',
                )
                .toList()
          : null,
    );

    context.pop(medicine);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(addMedicineFormProvider);
    final formNotifier = ref.read(addMedicineFormProvider.notifier);
    final isValid = formNotifier.validate(widget.isAddingToPrescription);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          widget.isAddingToPrescription
              ? (l10n?.addMedicineTitle ?? 'Thêm thuốc vào đơn')
              : (l10n?.addMedicineTitle ?? 'Thêm thuốc mới'),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 16.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      MedicineInfoSection(
                        isAddingToPrescription: widget.isAddingToPrescription,
                      ),
                      const SizedBox(height: 24),
                      const Divider(height: 1, color: AppColors.border),
                      const SizedBox(height: 24),

                      const ReminderSection(),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
              // Sticky Bottom Save Button
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(
                    top: BorderSide(color: AppColors.border, width: 1),
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: PrimaryButton(
                    text: l10n?.save ?? 'Lưu thuốc',
                    onPressed: isValid ? () => _save(context) : null,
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
