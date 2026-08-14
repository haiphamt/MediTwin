class ReminderModel {
  final String id;
  final String medicineName;
  final String dosage;
  final DateTime time;
  final bool isTaken;
  final bool isPrescription;
  final String? medicineId; // Linked to cabinet_items/medicine
  final List<Map<String, String>>? subMedicines;

  ReminderModel({
    required this.id,
    required this.medicineName,
    required this.dosage,
    required this.time,
    this.isTaken = false,
    this.isPrescription = false,
    this.medicineId,
    this.subMedicines,
  });

  ReminderModel copyWith({
    String? id,
    String? medicineName,
    String? dosage,
    DateTime? time,
    bool? isTaken,
    bool? isPrescription,
    String? medicineId,
    List<Map<String, String>>? subMedicines,
  }) {
    return ReminderModel(
      id: id ?? this.id,
      medicineName: medicineName ?? this.medicineName,
      dosage: dosage ?? this.dosage,
      time: time ?? this.time,
      isTaken: isTaken ?? this.isTaken,
      isPrescription: isPrescription ?? this.isPrescription,
      medicineId: medicineId ?? this.medicineId,
      subMedicines: subMedicines ?? this.subMedicines,
    );
  }
}
