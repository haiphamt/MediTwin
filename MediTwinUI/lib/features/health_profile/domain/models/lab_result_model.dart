class LabResultModel {
  final String id;
  final String title;
  final DateTime date;
  final String summary;
  final String status; // 'Bình thường' or 'Bất thường'
  final String? doctorName;
  final String? labCenter;

  const LabResultModel({
    required this.id,
    required this.title,
    required this.date,
    required this.summary,
    required this.status,
    this.doctorName,
    this.labCenter,
  });

  LabResultModel copyWith({
    String? id,
    String? title,
    DateTime? date,
    String? summary,
    String? status,
    String? doctorName,
    String? labCenter,
  }) {
    return LabResultModel(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      summary: summary ?? this.summary,
      status: status ?? this.status,
      doctorName: doctorName ?? this.doctorName,
      labCenter: labCenter ?? this.labCenter,
    );
  }
}
