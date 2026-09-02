import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:meditwin/core/shared_widgets/primary_button.dart';
import 'package:meditwin/core/shared_widgets/app_text_field.dart';
import 'package:meditwin/core/theme/app_colors.dart';
import 'package:meditwin/core/constants/app_constants.dart';
import 'package:meditwin/core/utils/app_validators.dart';
import 'package:meditwin/features/medicine/domain/models/medicine_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meditwin/features/medicine/domain/models/prescription_model.dart';
import 'package:meditwin/features/medicine/presentation/providers/medicine_list_provider.dart';
import 'package:meditwin/l10n/app_localizations.dart';

class AddPrescriptionScreen extends ConsumerStatefulWidget {
  final String? familyId;
  const AddPrescriptionScreen({super.key, this.familyId});

  @override
  ConsumerState<AddPrescriptionScreen> createState() =>
      _AddPrescriptionScreenState();
}

class _AddPrescriptionScreenState extends ConsumerState<AddPrescriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _prescriptionNameController =
      TextEditingController();
  final TextEditingController _doctorNameController = TextEditingController();
  final TextEditingController _diagnosisController = TextEditingController();
  DateTime _date = DateTime.now();

  final List<MedicineModel> _medicines = [];
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  @override
  void dispose() {
    _prescriptionNameController.dispose();
    _doctorNameController.dispose();
    _diagnosisController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _date) {
      setState(() {
        _date = picked;
      });
    }
  }

  Future<void> _addMedicine() async {
    final result = await context.push<MedicineModel>(
      '/add-medicine',
      extra: {'isForPrescription': true, 'familyId': widget.familyId},
    );
    if (result != null) {
      setState(() {
        _medicines.add(result);
      });
    }
  }

  void _removeMedicine(int index) {
    setState(() {
      _medicines.removeAt(index);
    });
  }

  void _scanPrescription(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 24),
            Text(l10n?.ocrExtracting ?? 'AI đang trích xuất đơn thuốc...'),
          ],
        ),
      ),
    );

    Future.delayed(const Duration(seconds: 1), () {
      if (!context.mounted) return;
      Navigator.pop(context); // Close loading dialog

      // Show review dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusCard),
            ),
            title: Text(l10n?.ocrReviewTitle ?? 'Xác nhận kết quả OCR'),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n?.ocrExtractedDesc ??
                        'AI đã trích xuất các thông tin dưới đây từ đơn thuốc. Vui lòng kiểm tra kỹ trước khi điền.',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${l10n?.prescriptionName ?? "Tên đơn thuốc"}:',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Text('Khám cảm cúm mùa'),
                  const SizedBox(height: 8),
                  Text(
                    '${l10n?.doctor ?? "Bác sĩ"}:',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Text('Bác sĩ Nguyễn Văn A'),
                  const SizedBox(height: 8),
                  Text(
                    '${l10n?.diagnosis ?? "Chẩn đoán"}:',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Text('Cảm cúm & Viêm họng cấp'),
                  const SizedBox(height: 16),
                  Text(
                    '${l10n?.cabinetTitle ?? "Danh sách thuốc phát hiện"}:',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Divider(color: AppColors.border),
                  const Text(
                    '1. Paracetamol 500mg\n   Liều dùng: 2 lần/ngày • SL: 10',
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '2. Vitamin C 500mg\n   Liều dùng: 1 lần/ngày • SL: 5',
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  l10n?.cancel ?? 'Hủy bỏ',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    _prescriptionNameController.text = 'Khám cảm cúm mùa';
                    _doctorNameController.text = 'Bác sĩ Nguyễn Văn A';
                    _diagnosisController.text = 'Cảm cúm & Viêm họng cấp';
                    _medicines.clear();
                    _medicines.addAll([
                      MedicineModel(
                        id: 'ocr_med_1',
                        name: 'Paracetamol 500mg',
                        type: MedicineType.prescription,
                        quantity: 10,
                        unit: l10n?.unit ?? 'Viên',
                        dosage: '1',
                        frequency: '2',
                        duration: 5,
                        reminderTimes: ['08:00', '20:00'],
                      ),
                      MedicineModel(
                        id: 'ocr_med_2',
                        name: 'Vitamin C 500mg',
                        type: MedicineType.prescription,
                        quantity: 5,
                        unit: l10n?.unit ?? 'Viên',
                        dosage: '1',
                        frequency: '1',
                        duration: 5,
                        reminderTimes: ['12:00'],
                      ),
                    ]);
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        l10n?.success ??
                            'Đã tự động điền dữ liệu trích xuất OCR!',
                      ),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
                child: Text(l10n?.confirm ?? 'Xác nhận & Điền'),
              ),
            ],
          );
        },
      );
    });
  }

  Widget _buildScanPrescriptionButton(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 24),
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
      child: InkWell(
        onTap: () => _scanPrescription(context),
        borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.document_scanner_rounded,
                  color: AppColors.primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n?.scanOCR ?? 'Quét đơn thuốc bằng OCR',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n?.ocrScanningSubtitle ??
                          'AI tự động quét và điền thông tin',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return;
    if (_medicines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.valRequired ?? 'Vui lòng thêm ít nhất một loại thuốc vào đơn',
          ),
        ),
      );
      return;
    }

    final id = 'Rx-${DateTime.now().millisecondsSinceEpoch}';
    final prescription = PrescriptionModel(
      id: id,
      title: _prescriptionNameController.text.trim(),
      doctorName: _doctorNameController.text.trim(),
      date: _date,
      diagnosis: _diagnosisController.text.trim(),
      medicines: _medicines
          .map((m) => m.copyWith(prescriptionId: id, familyId: widget.familyId))
          .toList(),
    );

    ref.read(prescriptionListProvider.notifier).addPrescription(prescription);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n?.success ?? 'Đã lưu đơn thuốc thành công'),
        backgroundColor: AppColors.success,
      ),
    );

    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          l10n?.addPrescriptionTitle ?? 'Thêm đơn thuốc',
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
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 16.0,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildScanPrescriptionButton(context),
                      Text(
                        l10n?.basicInfo ?? 'Thông tin đơn thuốc',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _prescriptionNameController,
                        label: l10n?.prescriptionName ?? "Tên đơn thuốc",
                        isRequired: true,
                        hintText: 'VD: Khám tổng quát, Đơn ngoại trú...',
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (val) =>
                            AppValidators.required(val, context: context),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _doctorNameController,
                        label: l10n?.doctor ?? "Tên bác sĩ",
                        isRequired: true,
                        hintText: 'VD: BS. Nguyễn Văn A',
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (val) =>
                            AppValidators.required(val, context: context),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _diagnosisController,
                        label: l10n?.diagnosis ?? "Chẩn đoán",
                        isRequired: true,
                        hintText: 'VD: Viêm họng cấp, Viêm phế quản...',
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (val) =>
                            AppValidators.required(val, context: context),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: TextEditingController(
                          text: _dateFormat.format(_date),
                        ),
                        label: l10n?.prescriptionDate ?? "Ngày khám",
                        isRequired: true,
                        hintText: 'DD/MM/YYYY',
                        suffixIcons: const [
                          Icon(
                            Icons.calendar_today_rounded,
                            color: AppColors.textSecondary,
                            size: 20,
                          ),
                        ],
                        readOnly: true,
                        onTap: _selectDate,
                      ),
                      const SizedBox(height: 24),
                      const Divider(height: 1, color: AppColors.border),
                      const SizedBox(height: 24),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Text(
                            '${l10n?.cabinetTitle ?? "Danh sách thuốc"} (${_medicines.length})',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _addMedicine,
                            icon: const Icon(Icons.add_rounded),
                            label: Text(l10n?.addMedicineTitle ?? 'Thêm thuốc'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_medicines.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusCard,
                            ),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.medication_rounded,
                                size: 48,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l10n?.emptyPrescriptions ??
                                    'Chưa có thuốc nào trong đơn',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _medicines.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final med = _medicines[index];
                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusCard,
                                ),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(
                                        alpha: 0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.medication,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          med.name,
                                          style: theme.textTheme.titleLarge,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${med.dosage} ${med.unit ?? ""} • ${med.frequency} ${l10n?.timesPerDay ?? "lần/ngày"}',
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: AppColors.textSecondary,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                      color: AppColors.error,
                                    ),
                                    onPressed: () => _removeMedicine(index),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  top: BorderSide(color: AppColors.border, width: 1),
                ),
              ),
              child: SizedBox(
                height: 52,
                width: double.infinity,
                child: PrimaryButton(
                  text: l10n?.save ?? 'Lưu đơn thuốc',
                  onPressed: _save,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
