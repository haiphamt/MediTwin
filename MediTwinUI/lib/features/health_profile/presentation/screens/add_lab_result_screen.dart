import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/shared_widgets/primary_button.dart';
import '../../../../core/shared_widgets/app_text_field.dart';
import '../../../../core/shared_widgets/app_chip.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../l10n/app_localizations.dart';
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
            colorScheme: Theme.of(
              context,
            ).colorScheme.copyWith(primary: AppColors.primary),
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
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusCard),
        ),
        content: Row(
          children: [
            const CircularProgressIndicator(color: AppColors.primary),
            const SizedBox(width: 24),
            Text(l10n?.ocrExtracting ?? 'AI đang phân tích tài liệu...'),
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
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusCard),
            ),
            backgroundColor: dialogTheme.colorScheme.surface,
            title: Text(
              l10n?.ocrReviewTitle ?? 'Xác nhận kết quả OCR',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n?.ocrExtractedDesc ??
                        'AI đã trích xuất các thông tin dưới đây từ ảnh chụp/PDF. Vui lòng kiểm tra kỹ trước khi điền.',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildOcrField(
                    dialogTheme,
                    l10n?.labResultName ?? 'Tên xét nghiệm',
                    'Xét nghiệm Sinh hóa Máu toàn phần',
                  ),
                  _buildOcrField(
                    dialogTheme,
                    l10n?.testDate ?? 'Ngày xét nghiệm',
                    '02/09/2026',
                  ),
                  _buildOcrField(
                    dialogTheme,
                    l10n?.status ?? 'Chỉ số',
                    'Glucose 6.4 mmol/L (H), Cholesterol 4.8 mmol/L',
                  ),
                  _buildOcrField(
                    dialogTheme,
                    l10n?.summary ?? 'Kết luận',
                    'Đường huyết cao hơn mức bình thường. Cần theo dõi thêm.',
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  l10n?.cancel ?? 'Hủy',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    _titleController.text = 'Xét nghiệm Sinh hóa Máu toàn phần';
                    _selectedDate = DateTime(2026, 9, 2);
                    _dateController.text = '02/09/2026';
                    _summaryController.text =
                        'Đường huyết cao hơn mức bình thường. Cần theo dõi thêm.';
                    _status = 'Bất thường';
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  l10n?.confirm ?? 'Xác nhận & Điền',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
      );
    });
  }

  Widget _buildOcrField(ThemeData theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(fontSize: 13, color: theme.colorScheme.onSurface),
          ),
        ],
      ),
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final newResult = LabResultModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        date: _selectedDate ?? DateTime.now(),
        summary: _summaryController.text.trim(),
        status: _status,
      );

      ref.read(labResultsProvider.notifier).addLabResult(newResult);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          l10n?.addLabResultTitle ?? 'Thêm kết quả xét nghiệm',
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
                      // OCR Button Card
                      InkWell(
                        onTap: _mockOcrScan,
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusCard,
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusCard,
                            ),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.15,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.document_scanner_rounded,
                                  color: AppColors.primary,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n?.scanOCR ?? 'Quét tài liệu / OCR',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      l10n?.ocrScanningSubtitle ??
                                          'Tự động đọc thông tin từ phiếu kết quả xét nghiệm',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Form Fields
                      AppTextField(
                        controller: _titleController,
                        label: l10n?.labResultName ?? "Tên xét nghiệm",
                        isRequired: true,
                        hintText: l10n?.labResultName ?? 'Tên xét nghiệm...',
                        validator: (val) =>
                            AppValidators.required(val, context: context),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _dateController,
                        label: l10n?.testDate ?? "Ngày xét nghiệm",
                        isRequired: true,
                        hintText: 'DD/MM/YYYY',
                        suffixIcons: const [
                          Icon(
                            Icons.calendar_today_rounded,
                            color: AppColors.textSecondary,
                            size: 20,
                          ),
                        ],
                        validator: (val) =>
                            AppValidators.required(val, context: context),
                        readOnly: true,
                        onTap: () => _selectDate(context),
                      ),
                      const SizedBox(height: 16),

                      // Status selector
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n?.status ?? 'Đánh giá chỉ số',
                            style: AppTypography.textTheme.titleSmall?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: AppChoiceChip(
                                  icon: Icons.check_circle_rounded,
                                  label: l10n?.statusNormal ?? 'Bình thường',
                                  isSelected: _status == 'Bình thường',
                                  onSelected: (selected) {
                                    if (selected) {
                                      setState(() => _status = 'Bình thường');
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: AppChoiceChip(
                                  icon: Icons.warning_rounded,
                                  label: l10n?.statusWarning ?? 'Bất thường',
                                  isSelected: _status == 'Bất thường',
                                  onSelected: (selected) {
                                    if (selected) {
                                      setState(() => _status = 'Bất thường');
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      AppTextField(
                        controller: _summaryController,
                        label: l10n?.summary ?? "Tóm tắt & Kết luận",
                        isRequired: true,
                        hintText:
                            l10n?.summary ??
                            'Tóm tắt kết quả hoặc dặn dò của bác sĩ...',
                        isExpandable: true,
                        minHeight: 76,
                        maxHeight: 140,
                        validator: (val) =>
                            AppValidators.required(val, context: context),
                      ),
                      const SizedBox(height: 24),
                    ],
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
                  width: double.infinity,
                  child: PrimaryButton(
                    text: l10n?.save ?? 'Lưu kết quả',
                    onPressed: _submit,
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
