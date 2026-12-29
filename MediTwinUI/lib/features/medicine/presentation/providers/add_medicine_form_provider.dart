import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_validators.dart';
import '../../domain/models/medicine_model.dart';

class AddMedicineFormState {
  final MedicineType selectedType;
  final bool isUnknownName;
  final MedicineShape shape;
  final Color color;
  final XFile? imageFile;
  final bool useDateRange;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool remindersEnabled;
  final int reminderCountPerDay;
  final List<TimeOfDay> reminderTimes;
  final MealTiming mealTiming;
  final DateTime? openedDate;
  final int? openShelfLifeDays;

  const AddMedicineFormState({
    this.selectedType = MedicineType.otc,
    this.isUnknownName = false,
    this.shape = MedicineShape.pill,
    this.color = AppColors.primary,
    this.imageFile,
    this.useDateRange = false,
    this.startDate,
    this.endDate,
    this.remindersEnabled = false,
    this.reminderCountPerDay = 1,
    this.reminderTimes = const [TimeOfDay(hour: 8, minute: 0)],
    this.mealTiming = MealTiming.none,
    this.openedDate,
    this.openShelfLifeDays,
  });

  AddMedicineFormState copyWith({
    MedicineType? selectedType,
    bool? isUnknownName,
    MedicineShape? shape,
    Color? color,
    XFile? imageFile,
    bool? useDateRange,
    DateTime? startDate,
    DateTime? endDate,
    bool? remindersEnabled,
    int? reminderCountPerDay,
    List<TimeOfDay>? reminderTimes,
    MealTiming? mealTiming,
    DateTime? openedDate,
    int? openShelfLifeDays,
  }) {
    return AddMedicineFormState(
      selectedType: selectedType ?? this.selectedType,
      isUnknownName: isUnknownName ?? this.isUnknownName,
      shape: shape ?? this.shape,
      color: color ?? this.color,
      imageFile: imageFile ?? this.imageFile,
      useDateRange: useDateRange ?? this.useDateRange,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderCountPerDay: reminderCountPerDay ?? this.reminderCountPerDay,
      reminderTimes: reminderTimes ?? this.reminderTimes,
      mealTiming: mealTiming ?? this.mealTiming,
      openedDate: openedDate ?? this.openedDate,
      openShelfLifeDays: openShelfLifeDays ?? this.openShelfLifeDays,
    );
  }
}

class AddMedicineFormNotifier extends Notifier<AddMedicineFormState> {
  final prescriptionNameController = TextEditingController();
  final nameController = TextEditingController();
  final quantityController = TextEditingController();
  final unitController = TextEditingController();
  final dosageController = TextEditingController();
  final frequencyController = TextEditingController();
  final durationController = TextEditingController();
  final medicineNoteController = TextEditingController();
  final reminderNoteController = TextEditingController();

  @override
  AddMedicineFormState build() {
    ref.onDispose(() {
      prescriptionNameController.dispose();
      nameController.dispose();
      quantityController.dispose();
      unitController.dispose();
      dosageController.dispose();
      frequencyController.dispose();
      durationController.dispose();
      medicineNoteController.dispose();
      reminderNoteController.dispose();
    });
    return const AddMedicineFormState();
  }

  void notifyListeners() {
    state = state
        .copyWith(); // Trigger rebuild for text field changes if needed
  }

  void setType(MedicineType type) {
    state = state.copyWith(
      selectedType: type,
      isUnknownName: type == MedicineType.prescription ? false : state.isUnknownName,
    );
  }

  void toggleUnknownName(bool isUnknown) {
    // BR-MED-005: Only OTC medicines can be marked unknown name
    if (state.selectedType == MedicineType.prescription) {
      state = state.copyWith(isUnknownName: false);
      return;
    }
    state = state.copyWith(isUnknownName: isUnknown);
  }

  void setOpenedDate(DateTime? date, {int shelfLifeDays = 30}) {
    state = state.copyWith(
      openedDate: date,
      openShelfLifeDays: shelfLifeDays,
    );
  }

  void setShape(MedicineShape newShape) {
    state = state.copyWith(shape: newShape);
  }

  void setColor(Color newColor) {
    state = state.copyWith(color: newColor);
  }

  void setImage(XFile image) {
    state = state.copyWith(imageFile: image);
  }

  void setUseDateRange(bool useRange) {
    state = state.copyWith(useDateRange: useRange);
  }

  void setDateRange(DateTime start, DateTime end) {
    state = state.copyWith(startDate: start, endDate: end);
  }

  void setRemindersEnabled(bool enabled) {
    var newTimes = state.reminderTimes;
    if (enabled && newTimes.isEmpty) {
      newTimes = _generateReminderTimes(state.reminderCountPerDay);
    }
    state = state.copyWith(remindersEnabled: enabled, reminderTimes: newTimes);
  }

  void setReminderCount(int count) {
    state = state.copyWith(
      reminderCountPerDay: count,
      reminderTimes: _generateReminderTimes(count),
    );
  }

  void updateReminderTime(int index, TimeOfDay time) {
    final times = List<TimeOfDay>.from(state.reminderTimes);
    times[index] = time;
    times.sort(
      (a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute),
    );
    state = state.copyWith(reminderTimes: times);
  }

  void setMealTiming(MealTiming timing) {
    state = state.copyWith(mealTiming: timing);
  }

  List<TimeOfDay> _generateReminderTimes(int count) {
    if (count <= 0) return [];
    final times = <TimeOfDay>[];
    final List<int> defaultHours = [8, 13, 19, 22, 10, 16];
    for (int i = 0; i < count; i++) {
      if (i < defaultHours.length) {
        times.add(TimeOfDay(hour: defaultHours[i], minute: 0));
      } else {
        times.add(const TimeOfDay(hour: 8, minute: 0));
      }
    }
    times.sort(
      (a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute),
    );
    return times;
  }

  bool validate(bool isAddingToPrescription) {
    if (!isAddingToPrescription &&
        state.selectedType == MedicineType.prescription) {
      if (AppValidators.required(prescriptionNameController.text) != null) {
        return false;
      }
    }
    if (!state.isUnknownName &&
        AppValidators.required(nameController.text) != null) {
      return false;
    }
    if (AppValidators.positiveNumber(quantityController.text) != null) {
      return false;
    }
    if (AppValidators.required(unitController.text) != null) return false;
    if (AppValidators.positiveNumber(dosageController.text) != null) {
      return false;
    }
    if (AppValidators.positiveNumber(frequencyController.text) != null) {
      return false;
    }
    if (!state.useDateRange &&
        AppValidators.positiveNumber(durationController.text) != null) {
      return false;
    }
    if (state.useDateRange &&
        (state.startDate == null || state.endDate == null)) {
      return false;
    }
    return true;
  }
}

final addMedicineFormProvider =
    NotifierProvider.autoDispose<AddMedicineFormNotifier, AddMedicineFormState>(
      () {
        return AddMedicineFormNotifier();
      },
    );
