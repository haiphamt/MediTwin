class ReminderModel {
  final String id;
  final String medicineName;
  final String dosage;
  final DateTime time;
  final bool isTaken;

  ReminderModel({
    required this.id,
    required this.medicineName,
    required this.dosage,
    required this.time,
    this.isTaken = false,
  });

  ReminderModel copyWith({
    String? id,
    String? medicineName,
    String? dosage,
    DateTime? time,
    bool? isTaken,
  }) {
    return ReminderModel(
      id: id ?? this.id,
      medicineName: medicineName ?? this.medicineName,
      dosage: dosage ?? this.dosage,
      time: time ?? this.time,
      isTaken: isTaken ?? this.isTaken,
    );
  }
}
