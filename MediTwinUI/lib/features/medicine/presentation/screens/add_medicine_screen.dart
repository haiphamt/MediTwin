import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/notifications/notification_service.dart';

import '../../../../core/shared_widgets/primary_button.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/models/medicine_model.dart';
import '../providers/add_medicine_form_provider.dart';
import '../providers/medicine_list_provider.dart';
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

  Future<void> _finishSave(MedicineModel medicine) async {
    if (medicine.reminderTimes?.isNotEmpty ?? false) {
      if (!await NotificationService.instance.requestPermissions()) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Chưa cấp quyền thông báo/báo thức. Tắt nhắc hoặc cấp quyền rồi lưu lại.',
              ),
            ),
          );
        }
        return;
      }
    }
    if (mounted) context.pop(medicine);
  }

  void _save(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    final formState = ref.read(addMedicineFormProvider);
    final formNotifier = ref.read(addMedicineFormProvider.notifier);

    if (!formNotifier.validate(widget.isAddingToPrescription)) {
      return;
    }

    final enteredName = formNotifier.nameController.text.trim();
    final addedQty = int.tryParse(formNotifier.quantityController.text) ?? 1;

    // BR-MED-004: Duplicate check if not adding to prescription and name is known
    if (!widget.isAddingToPrescription &&
        !formState.isUnknownName &&
        enteredName.isNotEmpty) {
      final existingMedicines =
          ref.read(medicineListProvider).asData?.value ?? [];
      final duplicate = existingMedicines.cast<MedicineModel?>().firstWhere(
        (m) =>
            m != null &&
            m.familyId == widget.familyId &&
            m.type == formState.selectedType &&
            m.name.trim().toLowerCase() == enteredName.toLowerCase(),
        orElse: () => null,
      );

      if (duplicate != null) {
        showDialog(
          context: context,
          builder: (dialogCtx) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.inventory_2_rounded, color: AppColors.primary),
                SizedBox(width: 10),
                Expanded(child: Text('Thuốc đã có trong tủ')),
              ],
            ),
            content: Text(
              'Thuốc "${duplicate.name}" đã có trong tủ thuốc với số lượng tồn ${duplicate.quantity ?? 0} ${duplicate.unit ?? "viên"}.\n\nBạn có muốn cộng dồn thêm $addedQty ${duplicate.unit ?? "viên"} vào thuốc hiện tại không?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx),
                child: const Text(
                  'Hủy',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogCtx);
                  // Create separate duplicate record
                  _commitNewMedicine(
                    formState,
                    formNotifier,
                    enteredName,
                    addedQty,
                  );
                },
                child: const Text('Tạo riêng'),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(dialogCtx);
                  try {
                    await ref
                        .read(medicineListProvider.notifier)
                        .updateQuantity(duplicate.id, addedQty);
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Chưa cộng dồn được thuốc: $e')),
                      );
                    }
                    return;
                  }
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Đã cộng dồn $addedQty ${duplicate.unit ?? "viên"} vào thuốc "${duplicate.name}"',
                      ),
                      backgroundColor: AppColors.success,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  context.pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Cộng dồn'),
              ),
            ],
          ),
        );
        return;
      }
    }

    _commitNewMedicine(formState, formNotifier, enteredName, addedQty);
  }

  void _commitNewMedicine(
    AddMedicineFormState formState,
    AddMedicineFormNotifier formNotifier,
    String enteredName,
    int addedQty,
  ) {
    final l10n = AppLocalizations.of(context);
    final String prescriptionId = const Uuid().v4();

    final medicine = MedicineModel(
      id: prescriptionId,
      name: formState.isUnknownName
          ? (l10n?.unknownDrugName ?? 'Thuốc không rõ tên')
          : enteredName,
      type: formState.selectedType,
      prescriptionId:
          (!widget.isAddingToPrescription &&
              formState.selectedType == MedicineType.prescription)
          ? formNotifier.prescriptionNameController.text.trim()
          : null,
      familyId: widget.familyId,
      quantity: addedQty,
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

    _finishSave(medicine);
  }

  Future<bool> _onWillPop() async {
    final formNotifier = ref.read(addMedicineFormProvider.notifier);
    final hasContent =
        formNotifier.nameController.text.trim().isNotEmpty ||
        formNotifier.quantityController.text.trim().isNotEmpty;

    if (!hasContent) return true;

    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hủy bỏ thông tin?'),
        content: const Text(
          'Dữ liệu thuốc đang nhập chưa được lưu và sẽ bị mất. Bạn có chắc chắn muốn rời khỏi màn hình này?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Tiếp tục nhập'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Rời khỏi'),
          ),
        ],
      ),
    );
    return shouldLeave ?? false;
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(addMedicineFormProvider);
    final formNotifier = ref.read(addMedicineFormProvider.notifier);
    final isValid = formNotifier.validate(widget.isAddingToPrescription);
    final l10n = AppLocalizations.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final canLeave = await _onWillPop();
        if (canLeave && context.mounted) {
          context.pop();
        }
      },
      child: Scaffold(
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
            onPressed: () async {
              final canLeave = await _onWillPop();
              if (canLeave && context.mounted) {
                context.pop();
              }
            },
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
      ),
    );
  }
}
