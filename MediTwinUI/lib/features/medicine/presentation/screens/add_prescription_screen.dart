import 'package:flutter/material.dart';
import 'package:meditwin/core/auth/auth_session.dart' show SessionException;

import '../../data/prescription_ocr_repository.dart';

import 'package:uuid/uuid.dart';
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
  DateTime? _date = DateTime.now();
  bool _scanning = false;
  final _dateController = TextEditingController(
    text: DateFormat('dd/MM/yyyy').format(DateTime.now()),
  );

  final List<MedicineModel> _medicines = [];
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  @override
  void dispose() {
    _prescriptionNameController.dispose();
    _doctorNameController.dispose();
    _diagnosisController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final firstDate = DateTime(1900);
    final lastDate = DateTime.now().add(const Duration(days: 365));
    final selected = _date ?? DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selected.isBefore(firstDate)
          ? firstDate
          : selected.isAfter(lastDate)
          ? lastDate
          : selected,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked != null && picked != _date) {
      setState(() {
        _date = picked;
        _dateController.text = _dateFormat.format(picked);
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

  void _leaveScreen() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/community');
    }
  }

  Future<void> _scanPrescription() async {
    if (_scanning) return;
    setState(() => _scanning = true);
    try {
      final repository = ref.read(prescriptionOcrProvider);
      final image = await repository.pickImage();
      if (image == null || !mounted) return;
      final bytes = await image.readAsBytes();
      final reading = await repository.scan(bytes);
      if (!mounted) return;
      setState(() => _scanning = false);
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Kiểm tra kết quả OCR'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Đối chiếu từng dòng với ảnh gốc. Chữ viết tay có thể được nhận dạng sai.',
                ),
                const SizedBox(height: 12),
                Image.memory(
                  bytes,
                  fit: BoxFit.contain,
                  semanticLabel: 'Ảnh đơn thuốc đã chọn',
                ),
                const SizedBox(height: 12),
                Text(
                  'Tên đơn: ${reading.title ?? "Không đọc được / không có trong ảnh"}',
                ),
                Text(
                  'Bác sĩ: ${reading.doctor ?? "Không đọc được / không có trong ảnh"}',
                ),
                Text(
                  'Chẩn đoán: ${reading.diagnosis ?? "Không đọc được / không có trong ảnh"}',
                ),
                Text(
                  'Ngày kê: ${reading.date == null ? "Không đọc được / không có trong ảnh" : _dateFormat.format(reading.date!)}',
                ),
                const Divider(),
                if (reading.medicines.isEmpty)
                  const Text(
                    'Chưa đọc rõ tên thuốc. Hãy chọn ảnh rõ hơn hoặc nhập tay.',
                  ),
                for (final entry in reading.medicines.asMap().entries) ...[
                  Text(
                    '${entry.key + 1}. ${entry.value.name}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    'Hướng dẫn trên ảnh: ${entry.value.note ?? "Chưa đọc được"}',
                  ),
                  Text(
                    'Số lượng: ${entry.value.quantity == null ? "Chưa có — cần bổ sung" : "${entry.value.quantity} ${entry.value.unit ?? ""}"}',
                  ),
                  const SizedBox(height: 12),
                ],
                for (final warning in reading.warnings)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      warning,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                const Text(
                  'Xác nhận sẽ thay nội dung biểu mẫu bằng kết quả này. Bạn vẫn cần bổ sung phần thiếu; chưa lưu đơn và chưa tạo lịch uống.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: reading.medicines.isEmpty
                  ? null
                  : () => Navigator.pop(dialogContext, true),
              child: const Text('Xác nhận và điền'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      setState(() {
        _prescriptionNameController.text = reading.title ?? '';
        _doctorNameController.text = reading.doctor ?? '';
        _diagnosisController.text = reading.diagnosis ?? '';
        _date = reading.date;
        _dateController.text = _date == null ? '' : _dateFormat.format(_date!);
        _medicines
          ..clear()
          ..addAll(reading.medicines);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Đã điền kết quả từ ảnh. Kiểm tra và bổ sung thông tin trước khi lưu.',
          ),
        ),
      );
    } on SessionException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Không thể đọc ảnh. Vui lòng thử lại; nội dung đã nhập vẫn được giữ nguyên.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<void> _editOcrMedicine(int index) async {
    final medicine = _medicines[index];
    final name = TextEditingController(text: medicine.name);
    final directions = TextEditingController(text: medicine.note);
    final quantity = TextEditingController(
      text: medicine.quantity?.toString() ?? '',
    );
    final unit = TextEditingController(text: medicine.unit);
    final key = GlobalKey<FormState>();
    final route = DialogRoute<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Kiểm tra thông tin thuốc'),
        content: SingleChildScrollView(
          child: Form(
            key: key,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: name,
                  decoration: const InputDecoration(
                    labelText: 'Tên thuốc và hàm lượng',
                  ),
                  maxLines: null,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Nhập tên thuốc'
                      : null,
                ),
                TextFormField(
                  controller: directions,
                  decoration: const InputDecoration(
                    labelText: 'Hướng dẫn ghi trên đơn',
                  ),
                  maxLines: null,
                ),
                TextFormField(
                  controller: quantity,
                  decoration: const InputDecoration(
                    labelText: 'Số lượng được cấp (nếu có)',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      value == null ||
                          value.trim().isEmpty ||
                          (int.tryParse(value) ?? 0) > 0
                      ? null
                      : 'Nhập số nguyên lớn hơn 0',
                ),
                TextFormField(
                  controller: unit,
                  decoration: const InputDecoration(
                    labelText: 'Đơn vị (nếu có)',
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () {
              if (key.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('Cập nhật'),
          ),
        ],
      ),
    );
    final confirmed = await Navigator.of(context).push(route);
    await route.completed;
    if (confirmed == true && mounted) {
      setState(() {
        _medicines[index] = MedicineModel(
          id: medicine.id,
          type: medicine.type,
          name: name.text.trim(),
          note: directions.text.trim(),
          quantity: int.tryParse(quantity.text),
          unit: unit.text.trim(),
        );
      });
    }
    name.dispose();
    directions.dispose();
    quantity.dispose();
    unit.dispose();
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
        onTap: _scanning ? null : _scanPrescription,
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
                      _scanning
                          ? 'Đang đọc ảnh đơn thuốc…'
                          : l10n?.scanOCR ?? 'Quét đơn thuốc bằng OCR',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _scanning
                          ? 'Vui lòng chờ kết quả nhận dạng'
                          : 'Chọn ảnh PNG, JPEG hoặc WebP • Tối đa 10 MB',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (_scanning)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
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

  Future<void> _save() async {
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

    final id = const Uuid().v4();
    final prescription = PrescriptionModel(
      id: id,
      title: _prescriptionNameController.text.trim(),
      doctorName: _doctorNameController.text.trim(),
      date: _date!,
      diagnosis: _diagnosisController.text.trim(),
      medicines: _medicines
          .map(
            (m) => m.copyWith(
              id: const Uuid().v4(),
              prescriptionId: id,
              familyId: widget.familyId,
            ),
          )
          .toList(),
    );

    try {
      await ref
          .read(prescriptionListProvider.notifier)
          .addPrescription(prescription);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      return;
    }
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n?.success ?? 'Đã lưu đơn thuốc thành công'),
        backgroundColor: AppColors.success,
      ),
    );

    _leaveScreen();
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
          onPressed: _leaveScreen,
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
                        controller: _dateController,
                        validator: (_) =>
                            _date == null ? 'Vui lòng chọn ngày kê đơn' : null,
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
                                          med.note ??
                                              (med.dosage == null &&
                                                      med.frequency == null
                                                  ? 'Chưa đọc được hướng dẫn dùng'
                                                  : [
                                                      if (med.dosage != null)
                                                        '${med.dosage} ${med.unit ?? ""}/lần',
                                                      if (med.frequency != null)
                                                        '${med.frequency} lần/ngày',
                                                    ].join(' • ')),
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: AppColors.textSecondary,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (med.id.startsWith('ocr-'))
                                    IconButton(
                                      tooltip: 'Sửa thuốc đã nhận dạng',
                                      onPressed: () => _editOcrMedicine(index),
                                      icon: const Icon(Icons.edit_outlined),
                                    ),
                                  IconButton(
                                    tooltip: 'Xóa thuốc khỏi đơn',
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
                  onPressed: _scanning ? null : _save,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
