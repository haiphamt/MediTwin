import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/domain/models/reminder_model.dart';
import '../../../home/presentation/providers/home_provider.dart';
import '../../domain/models/medicine_model.dart';
import '../providers/medicine_list_provider.dart';

class ScheduleCreateScreen extends ConsumerStatefulWidget {
  const ScheduleCreateScreen({super.key});

  @override
  ConsumerState<ScheduleCreateScreen> createState() => _ScheduleCreateScreenState();
}

class _ScheduleCreateScreenState extends ConsumerState<ScheduleCreateScreen> {
  final _formKey = GlobalKey<FormState>();

  // Selected source: 'medicine' or 'prescription'
  String _sourceType = 'medicine';
  MedicineModel? _selectedMedicine;
  String? _selectedPrescriptionId;
  String? _selectedPrescriptionTitle;

  final TextEditingController _dosageController =
      TextEditingController(text: '1');
  String _unit = 'viên';

  // Frequency
  int _frequencyType = 0; // 0: Hàng ngày, 1: Cách ngày, 2: Ngày trong tuần
  final Set<int> _selectedDays = {1, 2, 3, 4, 5, 6, 7}; // 1 = T2, 7 = CN

  // Intake times
  final List<TimeOfDay> _doseTimes = [
    const TimeOfDay(hour: 8, minute: 0),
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

  // BR-SCH-002: Check if any 2 doses are less than 4 hours apart
  String? _checkIntervalWarning() {
    if (_doseTimes.length < 2) return null;
    final sortedTimes = List<TimeOfDay>.from(_doseTimes)
      ..sort((a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));

    for (int i = 0; i < sortedTimes.length - 1; i++) {
      final t1 = sortedTimes[i].hour * 60 + sortedTimes[i].minute;
      final t2 = sortedTimes[i + 1].hour * 60 + sortedTimes[i + 1].minute;
      final diffMinutes = t2 - t1;
      if (diffMinutes < 240) {
        final hours = (diffMinutes / 60).toStringAsFixed(1);
        return 'Khoảng cách giữa cữ ${_formatTime(sortedTimes[i])} và ${_formatTime(sortedTimes[i + 1])} là $hours giờ (dưới 4 giờ). Uống thuốc quá gần nhau có thể làm tăng nồng độ thuốc. Hãy chắc chắn bạn đã có chỉ định của bác sĩ!';
      }
    }
    return null;
  }

  String _formatTime(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _pickTime(int index) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _doseTimes[index],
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
      });
    }
  }

  void _addDoseTime() {
    if (_doseTimes.length >= 6) return;
    TimeOfDay nextTime = const TimeOfDay(hour: 12, minute: 0);
    if (_doseTimes.length == 1) {
      nextTime = const TimeOfDay(hour: 20, minute: 0);
    } else if (_doseTimes.length == 2) {
      nextTime = const TimeOfDay(hour: 12, minute: 0);
    } else if (_doseTimes.length == 3) {
      nextTime = const TimeOfDay(hour: 16, minute: 0);
    }
    setState(() {
      _doseTimes.add(nextTime);
    });
  }

  void _removeDoseTime(int index) {
    if (_doseTimes.length <= 1) return;
    setState(() {
      _doseTimes.removeAt(index);
    });
  }

  void _saveSchedule() {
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
    if (_sourceType == 'prescription' && _selectedPrescriptionId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn đơn thuốc'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final now = DateTime.now();
    final dosageText = '${_dosageController.text.trim()} $_unit';

    for (int i = 0; i < _doseTimes.length; i++) {
      final t = _doseTimes[i];
      final reminderTime = DateTime(now.year, now.month, now.day, t.hour, t.minute);

      final newReminder = ReminderModel(
        id: 'sch_${DateTime.now().millisecondsSinceEpoch}_$i',
        medicineName: _sourceType == 'medicine'
            ? _selectedMedicine!.name
            : (_selectedPrescriptionTitle ?? 'Đơn thuốc'),
        dosage: dosageText,
        time: reminderTime,
        isTaken: false,
        medicineId: _sourceType == 'medicine' ? _selectedMedicine?.id : null,
        isPrescription: _sourceType == 'prescription',
      );

      ref.read(homeRemindersProvider.notifier).addReminder(newReminder);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Đã tạo lịch uống (${_doseTimes.length} cữ/ngày) thành công!',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final medicinesAsync = ref.watch(medicineListProvider);
    final prescriptionsAsync = ref.watch(prescriptionListProvider);
    final intervalWarning = _checkIntervalWarning();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          l10n?.createScheduleAction ?? 'Tạo lịch uống thuốc',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          color: AppColors.textPrimary,
          onPressed: () => context.pop(),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Nguồn thuốc (Thuốc lẻ hoặc Đơn thuốc)
                Text(
                  'Chọn nguồn thuốc',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: Center(
                          child: Text(
                            'Tủ thuốc cá nhân',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: _sourceType == 'medicine'
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: _sourceType == 'medicine'
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                        selected: _sourceType == 'medicine',
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.surface,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        onSelected: (val) {
                          if (val) {
                            setState(() {
                              _sourceType = 'medicine';
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ChoiceChip(
                        label: Center(
                          child: Text(
                            'Theo đơn thuốc',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: _sourceType == 'prescription'
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: _sourceType == 'prescription'
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                        selected: _sourceType == 'prescription',
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.surface,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        onSelected: (val) {
                          if (val) {
                            setState(() {
                              _sourceType = 'prescription';
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Chọn cụ thể thuốc hoặc đơn
                if (_sourceType == 'medicine')
                  medicinesAsync.when(
                    data: (meds) {
                      if (meds.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Text(
                            'Tủ thuốc chưa có loại thuốc nào. Vui lòng thêm thuốc trước.',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        );
                      }
                      return DropdownButtonFormField<MedicineModel>(
                        value: _selectedMedicine,
                        decoration: InputDecoration(
                          labelText: 'Thuốc cần tạo lịch *',
                          filled: true,
                          fillColor: AppColors.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                          prefixIcon: const Icon(Icons.medication_rounded),
                        ),
                        isExpanded: true,
                        items: meds.map((m) {
                          return DropdownMenuItem<MedicineModel>(
                            value: m,
                            child: Text(
                              '${m.name} (${m.quantity ?? 0} ${m.unit ?? "viên"})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedMedicine = val;
                            if (val?.unit?.isNotEmpty == true) {
                              _unit = val!.unit!;
                            }
                          });
                        },
                        validator: (val) =>
                            val == null ? 'Vui lòng chọn thuốc' : null,
                      );
                    },
                    loading: () => const LinearProgressIndicator(),
                    error: (_, _) => const Text('Lỗi tải danh sách thuốc'),
                  )
                else
                  prescriptionsAsync.when(
                    data: (prescriptions) {
                      if (prescriptions.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Text(
                            'Chưa có đơn thuốc nào được lưu.',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        );
                      }
                      return DropdownButtonFormField<String>(
                        value: _selectedPrescriptionId,
                        decoration: InputDecoration(
                          labelText: 'Đơn thuốc *',
                          filled: true,
                          fillColor: AppColors.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                          prefixIcon: const Icon(Icons.receipt_long_rounded),
                        ),
                        isExpanded: true,
                        items: prescriptions.map((p) {
                          return DropdownMenuItem<String>(
                            value: p.id,
                            child: Text(
                              '${p.title} (${p.doctorName})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedPrescriptionId = val;
                            final selected =
                                prescriptions.firstWhere((p) => p.id == val);
                            _selectedPrescriptionTitle = selected.title;
                          });
                        },
                        validator: (val) =>
                            val == null ? 'Vui lòng chọn đơn thuốc' : null,
                      );
                    },
                    loading: () => const LinearProgressIndicator(),
                    error: (_, _) => const Text('Lỗi tải danh sách đơn thuốc'),
                  ),

                const SizedBox(height: 20),

                // 2. Liều lượng mỗi lần uống
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        controller: _dosageController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Liều lượng mỗi lần *',
                          filled: true,
                          fillColor: AppColors.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                          prefixIcon: const Icon(Icons.colorize_rounded),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Nhập liều lượng';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        initialValue: _unit,
                        decoration: InputDecoration(
                          labelText: 'Đơn vị',
                          filled: true,
                          fillColor: AppColors.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                        ),
                        onChanged: (val) {
                          _unit = val.trim();
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // 3. Tần suất uống thuốc
                Text(
                  'Tần suất lặp lại',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ChoiceChip(
                      label: const Text('Hàng ngày'),
                      selected: _frequencyType == 0,
                      selectedColor: AppColors.primary.withValues(alpha: 0.15),
                      labelStyle: TextStyle(
                        color: _frequencyType == 0
                            ? AppColors.primary
                            : AppColors.textPrimary,
                        fontWeight: _frequencyType == 0
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                      onSelected: (val) {
                        if (val) setState(() => _frequencyType = 0);
                      },
                    ),
                    ChoiceChip(
                      label: const Text('Cách ngày'),
                      selected: _frequencyType == 1,
                      selectedColor: AppColors.primary.withValues(alpha: 0.15),
                      labelStyle: TextStyle(
                        color: _frequencyType == 1
                            ? AppColors.primary
                            : AppColors.textPrimary,
                        fontWeight: _frequencyType == 1
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                      onSelected: (val) {
                        if (val) setState(() => _frequencyType = 1);
                      },
                    ),
                    ChoiceChip(
                      label: const Text('Ngày trong tuần'),
                      selected: _frequencyType == 2,
                      selectedColor: AppColors.primary.withValues(alpha: 0.15),
                      labelStyle: TextStyle(
                        color: _frequencyType == 2
                            ? AppColors.primary
                            : AppColors.textPrimary,
                        fontWeight: _frequencyType == 2
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                      onSelected: (val) {
                        if (val) setState(() => _frequencyType = 2);
                      },
                    ),
                  ],
                ),

                if (_frequencyType == 2) ...[
                  const SizedBox(height: 14),
                  Row(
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
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: _selectedDays.contains(day)
                                  ? AppColors.primary
                                  : AppColors.surface,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _selectedDays.contains(day)
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              day == 7 ? 'CN' : 'T${day + 1}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: _selectedDays.contains(day)
                                    ? Colors.white
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],

                const SizedBox(height: 24),

                // 4. Các cữ uống trong ngày & Cảnh báo < 4 tiếng (BR-SCH-002)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'Các cữ uống (${_doseTimes.length} cữ/ngày)',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (_doseTimes.length < 6)
                      TextButton.icon(
                        onPressed: _addDoseTime,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Thêm cữ'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),

                // Cảnh báo BR-SCH-002 nếu khoảng cách < 4 tiếng
                if (intervalWarning != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.warning.withValues(alpha: 0.5),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: AppColors.warning,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            intervalWarning,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF92400E),
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Danh sách cữ uống
                Column(
                  children: List.generate(_doseTimes.length, (index) {
                    final time = _doseTimes[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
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
                              Icons.access_time_rounded,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              'Cữ ${index + 1}: ${_formatTime(time)}',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_calendar_rounded),
                            color: AppColors.primary,
                            tooltip: 'Đổi giờ',
                            onPressed: () => _pickTime(index),
                          ),
                          if (_doseTimes.length > 1)
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded),
                              color: AppColors.error,
                              tooltip: 'Xóa cữ',
                              onPressed: () => _removeDoseTime(index),
                            ),
                        ],
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 20),

                // 5. Thời điểm uống so với bữa ăn
                Text(
                  'Thời điểm uống thuốc',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ChoiceChip(
                      label: const Text('Sau ăn'),
                      selected: _mealTiming == MealTiming.after,
                      selectedColor: AppColors.primary.withValues(alpha: 0.15),
                      onSelected: (val) {
                        if (val) setState(() => _mealTiming = MealTiming.after);
                      },
                    ),
                    ChoiceChip(
                      label: const Text('Trước ăn'),
                      selected: _mealTiming == MealTiming.before,
                      selectedColor: AppColors.primary.withValues(alpha: 0.15),
                      onSelected: (val) {
                        if (val) setState(() => _mealTiming = MealTiming.before);
                      },
                    ),
                    ChoiceChip(
                      label: const Text('Trong bữa ăn'),
                      selected: _mealTiming == MealTiming.withMeal,
                      selectedColor: AppColors.primary.withValues(alpha: 0.15),
                      onSelected: (val) {
                        if (val) {
                          setState(() => _mealTiming = MealTiming.withMeal);
                        }
                      },
                    ),
                    ChoiceChip(
                      label: const Text('Không quan trọng'),
                      selected: _mealTiming == MealTiming.none,
                      selectedColor: AppColors.primary.withValues(alpha: 0.15),
                      onSelected: (val) {
                        if (val) setState(() => _mealTiming = MealTiming.none);
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // 6. Nhận thông báo nhắc nhở
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Bật thông báo nhắc nhở',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'Nhận chuông báo và banner nhắc nhở khi đến cữ thuốc',
                  ),
                  value: _enableNotification,
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    setState(() {
                      _enableNotification = val;
                    });
                  },
                ),

                const SizedBox(height: 32),

                // 7. Nút Lưu lịch uống
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _saveSchedule,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                    child: const Text(
                      'Lưu lịch uống thuốc',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
