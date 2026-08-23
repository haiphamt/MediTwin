

enum MedicineType { prescription, otc }

enum MedicineShape { pill, capsule, liquid, other }

enum MealTiming { before, after, withMeal, none }

class MedicineModel {
  final String id;
  final String name;
  final MedicineType type;
  final String? prescriptionId; // If linked to a prescription
  final String? familyId; // If null, it's personal. If set, it's a family shared medicine
  final int? quantity; // For OTC and some custom meds
  final String? unit;
  final String? dosage;
  final String? frequency;
  final int? duration;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool? isUnknownName;
  final MedicineShape? shape;
  final String? colorHex; // e.g., '#FF0000'
  final String? note;
  final String? photoPath;
  final MealTiming? mealTiming;
  final List<String>? reminderTimes;
  final String? indication; // Công dụng / Chỉ định
  final String? ownerName;

  const MedicineModel({
    required this.id,
    required this.name,
    required this.type,
    this.prescriptionId,
    this.familyId,
    this.quantity,
    this.unit,
    this.dosage,
    this.frequency,
    this.duration,
    this.startDate,
    this.endDate,
    this.isUnknownName,
    this.shape,
    this.colorHex,
    this.note,
    this.photoPath,
    this.mealTiming,
    this.reminderTimes,
    this.indication,
    this.ownerName,
  });

  MedicineModel copyWith({
    String? id,
    String? name,
    MedicineType? type,
    String? prescriptionId,
    String? familyId,
    int? quantity,
    String? unit,
    String? dosage,
    String? frequency,
    int? duration,
    DateTime? startDate,
    DateTime? endDate,
    bool? isUnknownName,
    MedicineShape? shape,
    String? colorHex,
    String? note,
    String? photoPath,
    MealTiming? mealTiming,
    List<String>? reminderTimes,
    String? indication,
    String? ownerName,
  }) {
    return MedicineModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      prescriptionId: prescriptionId ?? this.prescriptionId,
      familyId: familyId ?? this.familyId,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      duration: duration ?? this.duration,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isUnknownName: isUnknownName ?? this.isUnknownName,
      shape: shape ?? this.shape,
      colorHex: colorHex ?? this.colorHex,
      note: note ?? this.note,
      photoPath: photoPath ?? this.photoPath,
      mealTiming: mealTiming ?? this.mealTiming,
      reminderTimes: reminderTimes ?? this.reminderTimes,
      indication: indication ?? this.indication,
      ownerName: ownerName ?? this.ownerName,
    );
  }
}
