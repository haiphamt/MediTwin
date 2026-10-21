import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../data/repositories/mock_medicine_repository.dart';
import '../../data/repositories/local_medicine_repository.dart';
import '../../domain/models/medicine_model.dart';
import '../../domain/models/prescription_model.dart';
import '../providers/medicine_list_provider.dart';
import '../../../home/presentation/providers/home_provider.dart';
import '../../../../core/shared_widgets/primary_button.dart';
import '../../../../core/shared_widgets/app_quantity_stepper.dart';
import '../../../../core/shared_widgets/app_text_field.dart';

class ScheduleCreateScreen extends ConsumerStatefulWidget {
  const ScheduleCreateScreen({super.key});

  @override
  ConsumerState<ScheduleCreateScreen> createState() =>
      _ScheduleCreateScreenState();
}

class _ScheduleCreateScreenState extends ConsumerState<ScheduleCreateScreen> {
  final _formKey = GlobalKey<FormState>();

  // Nguồn thuốc: 'medicine' (Tủ thuốc cá nhân) hoặc 'prescription' (Theo đơn thuốc)
  String _sourceType = 'medicine';
  MedicineModel? _selectedMedicine;
  PrescriptionModel? _selectedPrescription;

  final TextEditingController _dosageController = TextEditingController(
    text: '1',
  );
  String _unit = 'viên';

  // Tần suất: 0: Hàng ngày, 1: Cách ngày, 2: Ngày trong tuần
  int _frequencyType = 0;
  final Set<int> _selectedDays = {1, 2, 3, 4, 5, 6, 7}; // 1 = T2 ... 7 = CN

  // Danh sách các cữ uống
  final List<TimeOfDay> _doseTimes = [
    const TimeOfDay(hour: 8, minute: 0),
    const TimeOfDay(hour: 20, minute: 0),
  ];

  MealTiming _mealTiming = MealTiming.after;
  bool _enableNotification = true;
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _dosageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  // BR-SCH-002: Cảnh báo khi khoảng cách 2 cữ uống dưới 4 giờ
  String? _checkIntervalWarning() {
    if (_doseTimes.length < 2) return null;
    final sortedTimes = List<TimeOfDay>.from(_doseTimes)
      ..sort(
        (a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute),
      );

    for (int i = 0; i < sortedTimes.length - 1; i++) {
      final t1 = sortedTimes[i].hour * 60 + sortedTimes[i].minute;
      final t2 = sortedTimes[i + 1].hour * 60 + sortedTimes[i + 1].minute;
      final diffMinutes = t2 - t1;
      if (diffMinutes < 240) {
        final hours = (diffMinutes / 60).toStringAsFixed(1);
        return 'Khoảng cách giữa cữ ${_formatTime(sortedTimes[i])} và ${_formatTime(sortedTimes[i + 1])} là $hours giờ (< 4h). Uống thuốc quá gần nhau có thể tăng tác dụng phụ!';
      }
    }
    return null;
  }

  String _formatTime(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  void _setDoseCount(int count) {
    if (count < 1) return;
    setState(() {
      final List<TimeOfDay> defaultPresets = [
        const TimeOfDay(hour: 8, minute: 0),
        const TimeOfDay(hour: 20, minute: 0),
        const TimeOfDay(hour: 12, minute: 30),
        const TimeOfDay(hour: 17, minute: 30),
        const TimeOfDay(hour: 10, minute: 0),
        const TimeOfDay(hour: 15, minute: 30),
        const TimeOfDay(hour: 7, minute: 0),
        const TimeOfDay(hour: 22, minute: 0),
      ];
      while (_doseTimes.length < count) {
        final idx = _doseTimes.length;
        if (idx < defaultPresets.length) {
          _doseTimes.add(defaultPresets[idx]);
        } else {
          _doseTimes.add(const TimeOfDay(hour: 8, minute: 0));
        }
      }
      while (_doseTimes.length > count) {
        _doseTimes.removeLast();
      }
      _doseTimes.sort(
        (a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute),
      );
    });
  }

  Future<void> _pickTime(int index) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _doseTimes[index],
      initialEntryMode: TimePickerEntryMode.input,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child ?? const SizedBox(),
        );
      },
    );
    if (picked != null) {
      setState(() {
        _doseTimes[index] = picked;
        _doseTimes.sort(
          (a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute),
        );
      });
    }
  }

  String _getMealTimingName(BuildContext context, MealTiming timing) {
    final l10n = AppLocalizations.of(context);
    switch (timing) {
      case MealTiming.before:
        return l10n?.mealTimingBefore ?? 'Trước ăn';
      case MealTiming.after:
        return l10n?.mealTimingAfter ?? 'Sau ăn';
      case MealTiming.withMeal:
        return l10n?.mealTimingWithMeal ?? 'Trong bữa ăn';
      case MealTiming.none:
        return l10n?.mealTimingNone ?? 'Không quan trọng';
    }
  }

  IconData _getMealTimingIcon(MealTiming timing) {
    switch (timing) {
      case MealTiming.before:
        return Icons.alarm_rounded;
      case MealTiming.after:
        return Icons.done_all_rounded;
      case MealTiming.withMeal:
        return Icons.flatware_rounded;
      case MealTiming.none:
        return Icons.restaurant_menu_rounded;
    }
  }

  void _showMedicinePickerBottomSheet(List<MedicineModel> medicines) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        String searchQuery = '';
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filtered = medicines.where((m) {
              return m.name.toLowerCase().contains(searchQuery.toLowerCase());
            }).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                children: [
                  // Handle bar
                  const SizedBox(height: 12),
                  Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Title
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Chọn thuốc từ tủ',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Search field
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: TextField(
                        onChanged: (val) {
                          setModalState(() {
                            searchQuery = val;
                          });
                        },
                        decoration: const InputDecoration(
                          hintText: 'Tìm kiếm tên thuốc...',
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: AppColors.textSecondary,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // List
                  Expanded(
                    child: filtered.isEmpty
                        ? const Center(
                            child: Text(
                              'Không tìm thấy thuốc phù hợp',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, idx) {
                              final med = filtered[idx];
                              final isSelected =
                                  _selectedMedicine?.id == med.id;
                              return InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () {
                                  setState(() {
                                    _selectedMedicine = med;
                                    if (med.unit?.isNotEmpty == true) {
                                      _unit = med.unit!;
                                    }
                                  });
                                  Navigator.pop(ctx);
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primary.withValues(
                                            alpha: 0.08,
                                          )
                                        : AppColors.surface,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primary
                                          : AppColors.border,
                                      width: isSelected ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE3F3FC),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.medication_rounded,
                                          color: Color(0xFF0288D1),
                                          size: 22,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              med.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                                color: AppColors.textPrimary,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              'Tồn kho: ${med.quantity ?? 0} ${med.unit ?? "viên"} • ${med.type == MedicineType.prescription ? "Kê đơn" : "Không kê đơn"}',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (isSelected)
                                        const Icon(
                                          Icons.check_circle_rounded,
                                          color: AppColors.primary,
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showPrescriptionPickerBottomSheet(
    List<PrescriptionModel> prescriptions,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Chọn đơn thuốc',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  itemCount: prescriptions.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final rx = prescriptions[idx];
                    final isSelected = _selectedPrescription?.id == rx.id;
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        setState(() {
                          _selectedPrescription = rx;
                        });
                        Navigator.pop(ctx);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary.withValues(alpha: 0.08)
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.border,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEDE9FE),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.receipt_long_rounded,
                                color: Color(0xFF7C3AED),
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    rx.displayTitle,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: AppColors.textPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${rx.doctorName} • ${rx.medicines.length} loại thuốc',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.primary,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveSchedule() async {
    if (!_formKey.currentState!.validate()) return;
    if (_sourceType == 'medicine' && _selectedMedicine == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn thuốc từ tủ thuốc'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (_sourceType == 'prescription' && _selectedPrescription == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn đơn thuốc cần nhắc'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_frequencyType == 2 && _selectedDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chọn ít nhất một ngày trong tuần')),
      );
      return;
    }
    if (_enableNotification &&
        !await NotificationService.instance.requestPermissions()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Cần cấp quyền thông báo và báo thức để bật lịch nhắc',
            ),
          ),
        );
      }
      return;
    }
    if (!mounted) return;
    try {
      final repository = ref.read(medicineRepositoryProvider);
      final medicines = _sourceType == 'medicine'
          ? [_selectedMedicine!]
          : _selectedPrescription!.medicines;
      for (final medicine in medicines) {
        await repository.updateMedicine(
          medicine.copyWith(
            dosage: _sourceType == 'medicine'
                ? _dosageController.text.trim()
                : medicine.dosage,
            unit: _sourceType == 'medicine' ? _unit : medicine.unit,
            mealTiming: _mealTiming,
            note: _notesController.text.trim().isNotEmpty
                ? _notesController.text.trim()
                : medicine.note,
            reminderTimes: _enableNotification
                ? _doseTimes.map(_formatTime).toSet().toList()
                : [],
          ),
        );
        if (repository is LocalMedicineRepository) {
          await repository.configureRecurrence(
            medicine.id,
            frequencyType: _frequencyType,
            weekdays: _selectedDays,
          );
        }
      }
      if (repository is LocalMedicineRepository) {
        await NotificationService.instance.reconcile(repository);
      }
      ref.invalidate(medicineListProvider);
      ref.invalidate(homeRemindersProvider);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Chưa lưu được lịch: $e')));
      }
      return;
    }
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline_rounded, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Đã tạo lịch uống (${_doseTimes.length} cữ/ngày) thành công!',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final medicinesAsync = ref.watch(medicineListProvider);
    final prescriptionsAsync = ref.watch(prescriptionListProvider);
    final intervalWarning = _checkIntervalWarning();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          l10n?.createScheduleAction ?? 'Tạo lịch uống thuốc',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
        scrolledUnderElevation: 0,
        elevation: 0,
        backgroundColor: AppColors.surface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          color: AppColors.textPrimary,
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
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ── Section 1: Thuốc & Liều lượng ──
                      _buildSectionCard(
                        title: 'Thông tin thuốc cần nhắc',
                        icon: Icons.medication_rounded,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Segmented Switcher Capsule
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _buildSourceTab(
                                      label: 'Tủ thuốc cá nhân',
                                      icon: Icons.medication_rounded,
                                      isSelected: _sourceType == 'medicine',
                                      onTap: () {
                                        setState(() {
                                          _sourceType = 'medicine';
                                        });
                                      },
                                    ),
                                  ),
                                  Expanded(
                                    child: _buildSourceTab(
                                      label: 'Theo đơn thuốc',
                                      icon: Icons.receipt_long_rounded,
                                      isSelected: _sourceType == 'prescription',
                                      onTap: () {
                                        setState(() {
                                          _sourceType = 'prescription';
                                        });
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Medicine / Prescription Selector Tile
                            if (_sourceType == 'medicine')
                              medicinesAsync.when(
                                data: (meds) {
                                  if (_selectedMedicine == null) {
                                    return _buildPickerEmptyTile(
                                      title: 'Chọn thuốc từ tủ thuốc',
                                      subtitle: 'Chạm để tìm và chọn thuốc',
                                      icon: Icons.medication_outlined,
                                      onTap: () =>
                                          _showMedicinePickerBottomSheet(meds),
                                    );
                                  }
                                  return _buildSelectedMedicineTile(
                                    title: _selectedMedicine!.name,
                                    subtitle:
                                        'Tồn kho: ${_selectedMedicine!.quantity ?? 0} ${_selectedMedicine!.unit ?? "viên"}',
                                    onTap: () =>
                                        _showMedicinePickerBottomSheet(meds),
                                  );
                                },
                                loading: () => const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(12.0),
                                    child: CircularProgressIndicator(),
                                  ),
                                ),
                                error: (_, __) => const Text(
                                  'Lỗi tải danh sách thuốc',
                                  style: TextStyle(color: AppColors.error),
                                ),
                              )
                            else
                              prescriptionsAsync.when(
                                data: (prescriptions) {
                                  if (_selectedPrescription == null) {
                                    return _buildPickerEmptyTile(
                                      title: 'Chọn đơn thuốc điều trị',
                                      subtitle:
                                          'Chạm để chọn đơn thuốc của bác sĩ',
                                      icon: Icons.receipt_long_outlined,
                                      onTap: () =>
                                          _showPrescriptionPickerBottomSheet(
                                            prescriptions,
                                          ),
                                    );
                                  }
                                  return _buildSelectedMedicineTile(
                                    title: _selectedPrescription!.displayTitle,
                                    subtitle:
                                        '${_selectedPrescription!.doctorName} • ${_selectedPrescription!.medicines.length} loại thuốc',
                                    onTap: () =>
                                        _showPrescriptionPickerBottomSheet(
                                          prescriptions,
                                        ),
                                    isPrescription: true,
                                  );
                                },
                                loading: () => const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(12.0),
                                    child: CircularProgressIndicator(),
                                  ),
                                ),
                                error: (_, __) => const Text(
                                  'Lỗi tải danh sách đơn thuốc',
                                  style: TextStyle(color: AppColors.error),
                                ),
                              ),

                            const SizedBox(height: 18),

                            // Liều lượng mỗi cữ
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Liều lượng mỗi lần',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      SizedBox(height: 2),
                                      Text(
                                        'Số lượng dùng cho 1 cữ uống',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Compact Stepper & Unit
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(100),
                                    border: Border.all(
                                      color: const Color(0xFFE2E8F0),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _buildStepperBtn(
                                        icon: Icons.remove_rounded,
                                        onTap: () {
                                          final current =
                                              double.tryParse(
                                                _dosageController.text,
                                              ) ??
                                              1.0;
                                          if (current > 0.5) {
                                            final next = current - 0.5;
                                            _dosageController.text =
                                                next == next.toInt()
                                                ? next.toInt().toString()
                                                : next.toString();
                                            setState(() {});
                                          }
                                        },
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                        ),
                                        child: Text(
                                          _dosageController.text,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      _buildStepperBtn(
                                        icon: Icons.add_rounded,
                                        onTap: () {
                                          final current =
                                              double.tryParse(
                                                _dosageController.text,
                                              ) ??
                                              1.0;
                                          final next = current + 0.5;
                                          _dosageController.text =
                                              next == next.toInt()
                                              ? next.toInt().toString()
                                              : next.toString();
                                          setState(() {});
                                        },
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary.withValues(
                                            alpha: 0.1,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: Text(
                                          _unit,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // ── Section 2: Lịch nhắc uống thuốc (Chuẩn hóa đồng bộ theo mẫu chung) ──
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ── Switch Header Card (Giống mẫu bên trái 100%) ──
                            InkWell(
                              onTap: () => setState(
                                () =>
                                    _enableNotification = !_enableNotification,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: _enableNotification
                                            ? AppColors.primary.withValues(
                                                alpha: 0.12,
                                              )
                                            : AppColors.offlineIndicator
                                                  .withValues(alpha: 0.1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.alarm_on_rounded,
                                        color: _enableNotification
                                            ? AppColors.primary
                                            : AppColors.textSecondary,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            l10n?.reminders ??
                                                'Lịch nhắc uống thuốc',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.textPrimary,
                                                  fontSize: 15,
                                                ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            _enableNotification
                                                ? (l10n?.remindersEnabled ??
                                                      'Đang bật lịch nhắc nhở')
                                                : (l10n?.remindersDisabled ??
                                                      'Bật để nhận thông báo uống thuốc'),
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color:
                                                      AppColors.textSecondary,
                                                  fontSize: 12,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Switch(
                                      value: _enableNotification,
                                      activeColor: AppColors.primary,
                                      activeTrackColor: AppColors.primary
                                          .withValues(alpha: 0.3),
                                      onChanged: (val) {
                                        setState(
                                          () => _enableNotification = val,
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            AnimatedCrossFade(
                              firstChild: const SizedBox.shrink(),
                              secondChild: Container(
                                decoration: const BoxDecoration(
                                  border: Border(
                                    top: BorderSide(
                                      color: AppColors.border,
                                      width: 1,
                                    ),
                                  ),
                                ),
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    // 1. Tần suất lặp lại
                                    Text(
                                      'Tần suất lặp lại',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary,
                                          ),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildFrequencyCard(
                                            label: 'Hàng ngày',
                                            sub: 'Mỗi ngày',
                                            isSelected: _frequencyType == 0,
                                            onTap: () => setState(
                                              () => _frequencyType = 0,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: _buildFrequencyCard(
                                            label: 'Cách ngày',
                                            sub: '2 ngày / lần',
                                            isSelected: _frequencyType == 1,
                                            onTap: () => setState(
                                              () => _frequencyType = 1,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: _buildFrequencyCard(
                                            label: 'Tùy chọn thứ',
                                            sub: 'Theo tuần',
                                            isSelected: _frequencyType == 2,
                                            onTap: () => setState(
                                              () => _frequencyType = 2,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (_frequencyType == 2) ...[
                                      const SizedBox(height: 12),
                                      _buildWeekdaySelector(),
                                    ],
                                    const SizedBox(height: 20),

                                    // 2. Số lần uống mỗi ngày (AppQuantityStepper)
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                l10n?.timesPerDay ??
                                                    'Số lần uống mỗi ngày',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color:
                                                          AppColors.textPrimary,
                                                    ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                l10n?.timesPerDaySubtitle ??
                                                    'Số cữ thuốc trong một ngày',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      color: AppColors
                                                          .textSecondary,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        AppQuantityStepper(
                                          value: _doseTimes.length,
                                          min: 1,
                                          max: 12,
                                          onChanged: (val) =>
                                              _setDoseCount(val),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),

                                    // 3. Các khung giờ (Chạm để sửa)
                                    Text(
                                      l10n?.tapToEditTime ??
                                          'Các khung giờ (Chạm để sửa)',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary,
                                          ),
                                    ),
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: _doseTimes
                                          .asMap()
                                          .entries
                                          .map((entry) {
                                            final idx = entry.key;
                                            final time = entry.value;
                                            return InkWell(
                                              onTap: () => _pickTime(idx),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 14,
                                                      vertical: 8,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: AppColors.primary
                                                      .withValues(alpha: 0.08),
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                  border: Border.all(
                                                    color: AppColors.primary
                                                        .withValues(alpha: 0.2),
                                                  ),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    const Icon(
                                                      Icons.access_time_rounded,
                                                      size: 14,
                                                      color: AppColors.primary,
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Text(
                                                      _formatTime(time),
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .labelMedium
                                                          ?.copyWith(
                                                            color: AppColors
                                                                .primary,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          })
                                          .toList(),
                                    ),

                                    // Warning banner if interval < 4 hours
                                    if (intervalWarning != null) ...[
                                      const SizedBox(height: 12),
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFFBEB),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color: const Color(0xFFFDE68A),
                                            width: 1.2,
                                          ),
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Icon(
                                              Icons.warning_amber_rounded,
                                              color: Color(0xFFD97706),
                                              size: 20,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                intervalWarning,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Color(0xFF92400E),
                                                  fontWeight: FontWeight.w600,
                                                  height: 1.35,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 20),

                                    // 4. Thời điểm dùng thuốc (Meal Timing)
                                    Text(
                                      l10n?.mealRelation ??
                                          'Thời điểm dùng thuốc',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary,
                                          ),
                                    ),
                                    const SizedBox(height: 10),
                                    SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        children: [
                                          MealTiming.before,
                                          MealTiming.after,
                                          MealTiming.withMeal,
                                          MealTiming.none,
                                        ].map((timing) {
                                          final isSelected =
                                              _mealTiming == timing;
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              right: 8.0,
                                            ),
                                            child: InkWell(
                                              onTap: () => setState(
                                                () => _mealTiming = timing,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(24),
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 16,
                                                      vertical: 10,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: isSelected
                                                      ? AppColors.primary
                                                      : Theme.of(context)
                                                            .colorScheme
                                                            .onSurface
                                                            .withValues(
                                                              alpha: 0.04,
                                                            ),
                                                  borderRadius:
                                                      BorderRadius.circular(24),
                                                  border: Border.all(
                                                    color: isSelected
                                                        ? AppColors.primary
                                                        : Colors.transparent,
                                                  ),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      _getMealTimingIcon(
                                                        timing,
                                                      ),
                                                      size: 15,
                                                      color: isSelected
                                                          ? Colors.white
                                                          : AppColors
                                                                .textSecondary,
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Text(
                                                      _getMealTimingName(
                                                        context,
                                                        timing,
                                                      ),
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .labelMedium
                                                          ?.copyWith(
                                                            color: isSelected
                                                                ? Colors.white
                                                                : AppColors
                                                                      .textPrimary,
                                                            fontWeight:
                                                                isSelected
                                                                    ? FontWeight
                                                                          .w600
                                                                    : FontWeight
                                                                          .normal,
                                                          ),
                                                    ),
                                                    if (isSelected) ...[
                                                      const SizedBox(width: 6),
                                                      const Icon(
                                                        Icons.check_rounded,
                                                        size: 14,
                                                        color: Colors.white,
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                    const SizedBox(height: 20),

                                    // 5. Ghi chú
                                    Text(
                                      l10n?.notes ?? 'Ghi chú',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary,
                                          ),
                                    ),
                                    const SizedBox(height: 10),
                                    AppTextField(
                                      controller: _notesController,
                                      hintText:
                                          'Lời dặn, nhắc nhở uống thuốc...',
                                      isExpandable: true,
                                      minHeight: 76,
                                      maxHeight: 140,
                                    ),
                                  ],
                                ),
                              ),
                              crossFadeState: _enableNotification
                                  ? CrossFadeState.showSecond
                                  : CrossFadeState.showFirst,
                              duration: const Duration(milliseconds: 250),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Sticky Bottom Action Bar
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(
                    top: BorderSide(color: Color(0xFFE2E8F0), width: 1),
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: PrimaryButton(
                    text: 'Lưu lịch uống thuốc',
                    onPressed: _saveSchedule,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Helper Widgets ──

  Widget _buildSectionCard({
    required Widget child,
    required String title,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0x061E293B),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Material(
        color: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 20, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildSourceTab({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(100),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPickerEmptyTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.4),
            style: BorderStyle.solid,
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedMedicineTile({
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isPrescription = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBBF7D0), width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isPrescription
                  ? const Color(0xFFEDE9FE)
                  : const Color(0xFFDCFCE7),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPrescription
                  ? Icons.receipt_long_rounded
                  : Icons.check_circle_rounded,
              color: isPrescription
                  ? const Color(0xFF7C3AED)
                  : const Color(0xFF16A34A),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF15803D),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Đổi',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepperBtn({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 16, color: AppColors.textPrimary),
      ),
    );
  }

  Widget _buildFrequencyCard({
    required String label,
    required String sub,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.08)
              : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primary : const Color(0xFFE2E8F0),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isSelected ? AppColors.primary : AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              sub,
              style: TextStyle(
                fontSize: 10.5,
                color: isSelected
                    ? AppColors.primary.withValues(alpha: 0.8)
                    : AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekdaySelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (int day = 1; day <= 7; day++)
          GestureDetector(
            onTap: () {
              setState(() {
                if (_selectedDays.contains(day)) {
                  if (_selectedDays.length > 1) {
                    _selectedDays.remove(day);
                  }
                } else {
                  _selectedDays.add(day);
                }
              });
            },
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: _selectedDays.contains(day)
                    ? AppColors.primary
                    : AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: _selectedDays.contains(day)
                      ? AppColors.primary
                      : const Color(0xFFCBD5E1),
                  width: 1.2,
                ),
                boxShadow: _selectedDays.contains(day)
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.25),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              alignment: Alignment.center,
              child: Text(
                day == 7 ? 'CN' : 'T${day + 1}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _selectedDays.contains(day)
                      ? Colors.white
                      : AppColors.textSecondary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
