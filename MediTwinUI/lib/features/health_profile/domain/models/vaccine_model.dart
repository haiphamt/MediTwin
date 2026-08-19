class VaccineModel {
  final String id;
  final String name;
  final DateTime date;
  final String dose;
  final String? location;
  final String? batch;
  final String? doctor;
  final String? reactions;
  final bool isScheduled;

  const VaccineModel({
    required this.id,
    required this.name,
    required this.date,
    required this.dose,
    this.location,
    this.batch,
    this.doctor,
    this.reactions,
    required this.isScheduled,
  });

  VaccineModel copyWith({
    String? id,
    String? name,
    DateTime? date,
    String? dose,
    String? location,
    String? batch,
    String? doctor,
    String? reactions,
    bool? isScheduled,
  }) {
    return VaccineModel(
      id: id ?? this.id,
      name: name ?? this.name,
      date: date ?? this.date,
      dose: dose ?? this.dose,
      location: location ?? this.location,
      batch: batch ?? this.batch,
      doctor: doctor ?? this.doctor,
      reactions: reactions ?? this.reactions,
      isScheduled: isScheduled ?? this.isScheduled,
    );
  }
}
