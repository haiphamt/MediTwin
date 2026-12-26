import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/shared_widgets/app_text_field.dart';
import '../../../../core/shared_widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/models/lab_result_model.dart';
import '../providers/health_records_provider.dart';

class AddLabResultScreen extends ConsumerStatefulWidget {
  const AddLabResultScreen({super.key});

  @override
  ConsumerState<AddLabResultScreen> createState() => _AddLabResultScreenState();
}

class _AddLabResultScreenState extends ConsumerState<AddLabResultScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _dateText = TextEditingController();
  final _summary = TextEditingController();
  final _doctor = TextEditingController();
  final _center = TextEditingController();
  final _id = const Uuid().v4();
  DateTime? _date;
  String _status = 'Chưa phân loại';
  bool _saving = false;

  @override
  void dispose() {
    for (final controller in [_title, _dateText, _summary, _doctor, _center]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _date ?? today,
      firstDate: DateTime(1900),
      lastDate: today,
    );
    if (!mounted || date == null) return;
    setState(() {
      _date = date;
      _dateText.text = DateFormat('dd/MM/yyyy').format(date);
    });
  }

  Future<void> _submit() async {
    if (_saving || !_form.currentState!.validate() || _date == null) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(labResultsProvider.notifier)
          .addLabResult(
            LabResultModel(
              id: _id,
              title: _title.text.trim(),
              date: _date!,
              status: _status,
              summary: _summary.text.trim(),
              doctorName: _doctor.text.trim().isEmpty
                  ? null
                  : _doctor.text.trim(),
              labCenter: _center.text.trim().isEmpty
                  ? null
                  : _center.text.trim(),
            ),
          );
      if (mounted) context.pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Vui lòng nhập thông tin.' : null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.addLabResultTitle ?? 'Thêm kết quả xét nghiệm'),
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              AppTextField(
                controller: _title,
                label: l10n?.labResultName ?? 'Tên xét nghiệm',
                isRequired: true,
                validator: _required,
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _dateText,
                label: l10n?.testDate ?? 'Ngày xét nghiệm',
                readOnly: true,
                isRequired: true,
                validator: _required,
                onTap: _pickDate,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _status,
                decoration: InputDecoration(
                  labelText: l10n?.status ?? 'Phân loại',
                ),
                items: [
                  const DropdownMenuItem(
                    value: 'Chưa phân loại',
                    child: Text('Chưa phân loại'),
                  ),
                  DropdownMenuItem(
                    value: 'Bình thường',
                    child: Text(l10n?.statusNormal ?? 'Bình thường'),
                  ),
                  DropdownMenuItem(
                    value: 'Bất thường',
                    child: Text(l10n?.statusWarning ?? 'Bất thường'),
                  ),
                ],
                onChanged: _saving
                    ? null
                    : (value) => setState(() => _status = value!),
              ),
              const SizedBox(height: 12),
              AppTextField(controller: _center, label: 'Cơ sở xét nghiệm'),
              const SizedBox(height: 12),
              AppTextField(controller: _doctor, label: 'Bác sĩ'),
              const SizedBox(height: 12),
              AppTextField(
                controller: _summary,
                label: l10n?.summary ?? 'Tóm tắt kết quả',
                isExpandable: true,
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                text: _saving ? 'Đang lưu…' : (l10n?.save ?? 'Lưu kết quả'),
                onPressed: _saving ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
