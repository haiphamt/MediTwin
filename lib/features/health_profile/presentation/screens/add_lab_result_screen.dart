import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/shared_widgets/primary_button.dart';
import '../../../../core/shared_widgets/app_text_field.dart';
import '../../../../core/utils/app_validators.dart';
import '../../domain/models/lab_result_model.dart';
import '../providers/health_records_provider.dart';

class AddLabResultScreen extends ConsumerStatefulWidget {
  const AddLabResultScreen({super.key});

  @override
  ConsumerState<AddLabResultScreen> createState() => _AddLabResultScreenState();
}

class _AddLabResultScreenState extends ConsumerState<AddLabResultScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _dateController = TextEditingController();
  final _summaryController = TextEditingController();
  
  DateTime? _selectedDate;
  String _status = 'Bình thường';

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _summaryController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.primary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  void _mockOcrScan() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radiusCard)),
        content: const Row(
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(width: 24),
            Text('AI đang phân tích tài liệu...'),
          ],
        ),
      ),
    );

    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      Navigator.pop(context); // Close loading dialog

      // Show review dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          final dialogTheme = Theme.of(context);
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radiusCard)),
            backgroundColor: dialogTheme.colorScheme.surface,
            title: const Text('Xác nhận kết quả OCR', style: TextStyle(fontWeight: FontWeight.bold)),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'AI đã trích xuất các thông tin dưới đây từ ảnh chụp/PDF. Vui lòng kiểm tra kỹ trước khi điền.',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  const Text('Tên xét nghiệm:', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  const Text('Xét nghiệm Máu Toàn Phần', style: TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 12),
                  const Text('Ngày xét nghiệm:', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  const Text('26/07/2026', style: TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 12),
                  const Text('Tóm tắt / Kết luận:', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  const Text('Hồng cầu và bạch cầu trong giới hạn bình thường. Đường huyết lúc đói hơi cao.', style: TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 12),
                  const Text('Trạng thái:', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  Text(
                    'Bất thường (Đường huyết: 6.4 mmol/L)',
                    style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600),
                  ),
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
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radiusButton)),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    _titleController.text = 'Xét nghiệm Máu Toàn Phần';
                    _selectedDate = DateTime(2026, 7, 26);
                    _dateController.text = '26/07/2026';
                    _summaryController.text = 'Hồng cầu và bạch cầu trong giới hạn bình thường. Đường huyết lúc đói hơi cao (6.4 mmol/L).';
                    _status = 'Bất thường';
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Đã tự động điền dữ liệu trích xuất OCR!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                child: const Text('Xác nhận & Điền', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      );
    });
  }

  void _saveLabResult() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn ngày xét nghiệm.')),
      );
      return;
    }

    final result = LabResultModel(
      id: 'lr_${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      date: _selectedDate!,
      summary: _summaryController.text.trim(),
      status: _status,
      doctorName: 'BS. Trần Văn A', // Default mock doctor
      labCenter: 'Bệnh viện Đa khoa Tâm Anh', // Default mock center
    );

    await ref.read(labResultsProvider.notifier).addLabResult(result);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã lưu kết quả xét nghiệm thành công!'), backgroundColor: Colors.green),
      );
      context.pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thêm kết quả xét nghiệm', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Scanner Card (No purple, use AppColors.primary)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(15),
                          borderRadius: BorderRadius.circular(AppConstants.radiusCard),
                          border: Border.all(color: AppColors.primary.withAlpha(40), width: 1.5),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.document_scanner_rounded, size: 40, color: AppColors.primary),
                            const SizedBox(height: 12),
                            const Text(
                              'Số hóa bằng AI (OCR)',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Đọc kết quả xét nghiệm tự động từ ảnh chụp hoặc PDF',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: _mockOcrScan,
                              icon: const Icon(Icons.camera_alt_rounded, size: 18),
                              label: const Text('Quét kết quả', style: TextStyle(fontWeight: FontWeight.bold)),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.radiusButton)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      AppTextField(
                        controller: _titleController,
                        label: 'Tên xét nghiệm *',
                        hintText: 'VD: Xét nghiệm Máu Toàn Phần, Siêu âm...',
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (val) => AppValidators.required(val, message: 'Vui lòng nhập tên xét nghiệm.'),
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: () => _selectDate(context),
                        child: AbsorbPointer(
                          child: AppTextField(
                            controller: _dateController,
                            label: 'Ngày xét nghiệm *',
                            hintText: 'Chọn ngày thực hiện',
                            suffixIcon: const Icon(Icons.calendar_today_rounded, color: AppColors.primary),
                            autovalidateMode: AutovalidateMode.onUserInteraction,
                            validator: (val) => AppValidators.required(val, message: 'Vui lòng chọn ngày xét nghiệm.'),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _summaryController,
                        label: 'Tóm tắt / Kết luận *',
                        hintText: 'Nhập kết luận tóm tắt từ bác sĩ...',
                        maxLines: 4,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (val) => AppValidators.required(val, message: 'Vui lòng nhập kết luận tóm tắt.'),
                      ),
                      const SizedBox(height: 20),
                      Text('Trạng thái kết quả', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<String>(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Bình thường'),
                              value: 'Bình thường',
                              groupValue: _status,
                              onChanged: (val) => setState(() => _status = val!),
                              activeColor: AppColors.primary,
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<String>(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Bất thường'),
                              value: 'Bất thường',
                              groupValue: _status,
                              onChanged: (val) => setState(() => _status = val!),
                              activeColor: AppColors.error,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border, width: 1)),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: PrimaryButton(
                    text: 'Lưu kết quả',
                    onPressed: _saveLabResult,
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
