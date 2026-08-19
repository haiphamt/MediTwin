import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/shared_widgets/primary_button.dart';
import '../../../../core/shared_widgets/app_text_field.dart';
import '../../../../core/utils/app_validators.dart';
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

  void _saveVaccine() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn ngày tiêm chủng.')),
      );
      return;
    }

    final vaccine = VaccineModel(
      id: 'v_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      date: _selectedDate!,
      dose: _doseController.text.trim(),
      location: _locationController.text.trim().isEmpty ? null : _locationController.text.trim(),
      batch: _batchController.text.trim().isEmpty ? null : _batchController.text.trim(),
      doctor: _doctorController.text.trim().isEmpty ? null : _doctorController.text.trim(),
      reactions: _reactionsController.text.trim().isEmpty ? null : _reactionsController.text.trim(),
      isScheduled: _isScheduled,
    );

    // Save using provider
    await ref.read(vaccinesProvider.notifier).addVaccine(vaccine);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã lưu thông tin tiêm chủng thành công!'), backgroundColor: Colors.green),
      );
      context.pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thêm lịch tiêm chủng', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextField(
                        controller: _nameController,
                        label: 'Tên vắc xin / Bệnh ngăn ngừa *',
                        hintText: 'VD: Cúm mùa, Viêm gan B, Sởi...',
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (val) => AppValidators.required(val, message: 'Vui lòng nhập tên vắc xin.'),
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: () => _selectDate(context),
                        child: AbsorbPointer(
                          child: AppTextField(
                            controller: _dateController,
                            label: 'Ngày tiêm *',
                            hintText: 'Chọn ngày tiêm chủng',
                            suffixIcon: const Icon(Icons.calendar_today_rounded, color: AppColors.primary),
                            autovalidateMode: AutovalidateMode.onUserInteraction,
                            validator: (val) => AppValidators.required(val, message: 'Vui lòng chọn ngày tiêm.'),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _doseController,
                        label: 'Mũi tiêm *',
                        hintText: 'VD: Mũi 1, Mũi 2, Mũi nhắc lại...',
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (val) => AppValidators.required(val, message: 'Vui lòng nhập thông tin mũi tiêm.'),
                      ),
                      const SizedBox(height: 16),
                      SwitchListTile(
                        title: const Text('Đây là lịch hẹn tiêm dự kiến (Chưa tiêm)'),
                        subtitle: const Text('Bật nếu chưa tiêm chủng và muốn nhận nhắc nhở lịch hẹn'),
                        value: _isScheduled,
                        activeColor: AppColors.primary,
                        contentPadding: EdgeInsets.zero,
                        onChanged: (val) {
                          setState(() {
                            _isScheduled = val;
                          });
                        },
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _locationController,
                        label: 'Địa điểm tiêm',
                        hintText: 'VD: VNVC Hoàng Văn Thụ, Trạm Y tế...',
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _batchController,
                        label: 'Số lô vắc xin (Batch No.)',
                        hintText: 'VD: LOT-VXG2026',
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _doctorController,
                        label: 'Bác sĩ thực hiện/chỉ định',
                        hintText: 'VD: BS. Nguyễn Văn A',
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _reactionsController,
                        label: 'Phản ứng sau tiêm',
                        hintText: 'VD: Sốt nhẹ, sưng đỏ vết tiêm...',
                        maxLines: 3,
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
                    text: 'Lưu lịch tiêm',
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
