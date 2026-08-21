import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:meditwin/core/shared_widgets/primary_button.dart';
import 'package:meditwin/core/theme/app_colors.dart';
import 'package:meditwin/core/constants/app_constants.dart';
import 'package:meditwin/features/medicine/domain/models/medicine_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meditwin/features/medicine/domain/models/prescription_model.dart';
import 'package:meditwin/features/medicine/presentation/providers/medicine_list_provider.dart';

class AddPrescriptionScreen extends ConsumerStatefulWidget {
  final String? familyId;
  const AddPrescriptionScreen({super.key, this.familyId});

  @override
  ConsumerState<AddPrescriptionScreen> createState() => _AddPrescriptionScreenState();
}

class _AddPrescriptionScreenState extends ConsumerState<AddPrescriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _prescriptionNameController = TextEditingController();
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
      extra: {
        'isForPrescription': true,
        'familyId': widget.familyId,
      },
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
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 24),
            Text('AI đang trích xuất đơn thuốc...'),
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
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radiusCard)),
            title: const Text('Xác nhận kết quả OCR'),
            content: const SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'AI đã trích xuất các thông tin dưới đây từ đơn thuốc. Vui lòng kiểm tra kỹ trước khi điền.',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                  SizedBox(height: 16),
                  Text('Tên đơn thuốc:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('Khám cảm cúm mùa'),
                  SizedBox(height: 8),
                  Text('Bác sĩ:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('Bác sĩ Nguyễn Văn A'),
                  SizedBox(height: 8),
                  Text('Chẩn đoán:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('Cảm cúm & Viêm họng cấp'),
                  SizedBox(height: 16),
                  Text('Danh sách thuốc phát hiện:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Divider(color: AppColors.border),
                  Text('1. Paracetamol 500mg\n   Liều dùng: Sáng 1 viên, Tối 1 viên (2 lần/ngày) • SL: 10 viên'),
                  SizedBox(height: 8),
                  Text('2. Vitamin C 500mg\n   Liều dùng: Trưa 1 viên (1 lần/ngày) • SL: 5 viên'),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Hủy bỏ', style: TextStyle(color: AppColors.textSecondary)),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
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
                        unit: 'Viên',
                        dosage: '1 viên',
                        frequency: '2',
                        duration: 5,
                        reminderTimes: ['08:00', '20:00'],
                      ),
                      MedicineModel(
                        id: 'ocr_med_2',
                        name: 'Vitamin C 500mg',
                        type: MedicineType.prescription,
                        quantity: 5,
                        unit: 'Viên',
                        dosage: '1 viên',
                        frequency: '1',
                        duration: 5,
                        reminderTimes: ['12:00'],
                      ),
                    ]);
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Đã tự động điền dữ liệu trích xuất OCR!'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
                child: const Text('Xác nhận & Điền'),
              ),
            ],
          );
        },
      );
    });
  }

  Widget _buildScanPrescriptionButton(BuildContext context) {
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
                child: const Icon(Icons.document_scanner_rounded, color: AppColors.primary, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Quét đơn thuốc bằng OCR',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'AI tự động quét và điền thông tin',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_medicines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng thêm ít nhất một loại thuốc vào đơn')),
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
      medicines: _medicines.map((m) => m.copyWith(
        prescriptionId: id,
        familyId: widget.familyId,
      )).toList(),
    );


    ref.read(prescriptionListProvider.notifier).addPrescription(prescription);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã lưu đơn thuốc từ ${_doctorNameController.text.trim()}'),
        backgroundColor: AppColors.success,
      ),
    );

    context.pop();
  }

  InputDecoration _filledDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppColors.surface,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thêm đơn thuốc', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
        scrolledUnderElevation: 0,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildScanPrescriptionButton(context),
                      Text(
                        'Thông tin đơn thuốc',
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _prescriptionNameController,
                        decoration: _filledDecoration('Tên đơn thuốc (VD: Khám tổng quát) *'),

                        validator: (val) => val == null || val.trim().isEmpty ? 'Bắt buộc' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _doctorNameController,
                        decoration: _filledDecoration('Tên bác sĩ *'),
                        validator: (val) => val == null || val.trim().isEmpty ? 'Bắt buộc' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _diagnosisController,
                        decoration: _filledDecoration('Chẩn đoán *'),
                        validator: (val) => val == null || val.trim().isEmpty ? 'Bắt buộc' : null,
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        onTap: _selectDate,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.calendar_today_rounded, color: theme.colorScheme.primary),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Ngày khám: ${_dateFormat.format(_date)}',
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ),

                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Text(
                            'Danh sách thuốc (${_medicines.length})',
                            style: theme.textTheme.titleLarge,
                          ),
                          TextButton.icon(
                            onPressed: _addMedicine,
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Thêm thuốc'),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),
                      if (_medicines.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(AppConstants.radiusCard),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              const Icon(Icons.medication_rounded, size: 48, color: AppColors.textSecondary),
                              const SizedBox(height: 16),
                              Text(
                                'Chưa có thuốc nào trong đơn',
                                style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _medicines.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final med = _medicines[index];
                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(AppConstants.radiusCard),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(Icons.medication, color: AppColors.primary),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(med.name, style: theme.textTheme.titleLarge),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${med.dosage} • ${med.frequency} lần/ngày',
                                          style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle_outline, color: AppColors.error),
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
                border: Border(top: BorderSide(color: AppColors.border, width: 1)),
              ),
              child: SizedBox(
                height: 52,
                width: double.infinity,
                child: PrimaryButton(
                  text: 'Lưu đơn thuốc',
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
