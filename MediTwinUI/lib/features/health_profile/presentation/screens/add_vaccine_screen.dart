import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/shared_widgets/primary_button.dart';
import '../../../../core/shared_widgets/app_text_field.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/models/vaccine_model.dart';
import '../providers/health_records_provider.dart';

class AddVaccineScreen extends ConsumerStatefulWidget {
  const AddVaccineScreen({super.key});

  @override
  ConsumerState<AddVaccineScreen> createState() => _AddVaccineScreenState();
}

class _AddVaccineScreenState extends ConsumerState<AddVaccineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dateController = TextEditingController();
  final _doseController = TextEditingController();
  final _locationController = TextEditingController();
  final _batchController = TextEditingController();
  final _doctorController = TextEditingController();
  final _reactionsController = TextEditingController();

  DateTime? _selectedDate;
  bool _isScheduled = false;

  @override
  void dispose() {
    _nameController.dispose();
    _dateController.dispose();
    _doseController.dispose();
    _locationController.dispose();
    _batchController.dispose();
    _doctorController.dispose();
    _reactionsController.dispose();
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

  void _saveVaccine() async {
    final l10n = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n?.valRequired ?? 'Vui lòng chọn ngày tiêm chủng.'),
        ),
      );
      return;
    }

    final vaccine = VaccineModel(
      id: 'v_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      date: _selectedDate!,
      dose: _doseController.text.trim(),
      location: _locationController.text.trim().isEmpty
          ? null
          : _locationController.text.trim(),
      batch: _batchController.text.trim().isEmpty
          ? null
          : _batchController.text.trim(),
      doctor: _doctorController.text.trim().isEmpty
          ? null
          : _doctorController.text.trim(),
      reactions: _reactionsController.text.trim().isEmpty
          ? null
          : _reactionsController.text.trim(),
      isScheduled: _isScheduled,
    );

    // Save using provider
    await ref.read(vaccinesProvider.notifier).addVaccine(vaccine);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.success ?? 'Đã lưu thông tin tiêm chủng thành công!',
          ),
          backgroundColor: Colors.green,
        ),
      );
      context.pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          l10n?.addVaccineTitle ?? 'Thêm thông tin tiêm chủng',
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
                      AppTextField(
                        controller: _nameController,
                        label: l10n?.vaccineName ?? "Tên vắc xin",
                        isRequired: true,
                        hintText:
                            l10n?.vaccineName ?? 'VD: Cúm mùa, Viêm gan B...',
                        validator: (val) =>
                            AppValidators.required(val, context: context),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _doseController,
                        label: l10n?.dosage ?? "Liều lượng / Mũi tiêm",
                        isRequired: true,
                        hintText: l10n?.dosage ?? 'VD: Mũi 1, Mũi nhắc lại...',
                        validator: (val) =>
                            AppValidators.required(val, context: context),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _dateController,
                        label: l10n?.vaccineDate ?? "Ngày tiêm",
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
                        onTap: () => _selectDate(context),
                        readOnly: true,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _locationController,
                        label: l10n?.location ?? 'Nơi tiêm chủng',
                        hintText:
                            l10n?.location ?? 'VD: VNVC, Trạm Y tế Phường...',
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _batchController,
                        label: l10n?.batchNumber ?? 'Số lô (Batch number)',
                        hintText: l10n?.batchNumber ?? 'VD: AB123456',
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _doctorController,
                        label: l10n?.doctor ?? 'Bác sĩ / Nhân viên y tế',
                        hintText: l10n?.doctor ?? 'VD: BS. Nguyễn Văn A',
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _reactionsController,
                        label: l10n?.reactions ?? 'Phản ứng sau tiêm',
                        hintText:
                            l10n?.reactions ??
                            'VD: Sốt nhẹ 38 độ, đau chỗ tiêm...',
                        isExpandable: true,
                        minHeight: 76,
                        maxHeight: 140,
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border, width: 1),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.event_available_rounded,
                                color: AppColors.primary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n?.statusScheduled ??
                                        'Đặt làm lịch hẹn trong tương lai',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n?.reminders ??
                                        'Đánh dấu nếu đây là mũi tiêm bạn chuẩn bị thực hiện',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: _isScheduled,
                              activeColor: AppColors.primary,
                              activeTrackColor: AppColors.primary.withValues(
                                alpha: 0.3,
                              ),
                              onChanged: (val) {
                                setState(() {
                                  _isScheduled = val;
                                });
                              },
                            ),
                          ],
                        ),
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
                    text: l10n?.save ?? 'Lưu thông tin',
                    onPressed: _saveVaccine,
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
