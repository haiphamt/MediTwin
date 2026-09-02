import 'medicine_model.dart';

class PrescriptionModel {
  final String id;
  final String? title;
  final String doctorName;
  final DateTime date;
  final String diagnosis;
  final List<MedicineModel> medicines;
  final int quantity;
  final String? ownerName;

  const PrescriptionModel({
    required this.id,
    this.title,
    required this.doctorName,
    required this.date,
    required this.diagnosis,
    required this.medicines,
    this.quantity = 1,
    this.ownerName,
  });

  String get displayTitle {
    final raw = (title != null && title!.trim().isNotEmpty)
        ? title!.trim()
        : diagnosis;
    if (raw.toLowerCase().startsWith('đơn thuốc ')) {
      final stripped = raw.substring(10).trim();
      if (stripped.isNotEmpty) return stripped;
    } else if (raw.toLowerCase() == 'đơn thuốc') {
      return (diagnosis.isNotEmpty && diagnosis.toLowerCase() != 'đơn thuốc')
          ? diagnosis
          : raw;
    }
    return raw;
  }

  PrescriptionModel copyWith({
    String? id,
    String? title,
    String? doctorName,
    DateTime? date,
    String? diagnosis,
    List<MedicineModel>? medicines,
    int? quantity,
    String? ownerName,
  }) {
    return PrescriptionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      doctorName: doctorName ?? this.doctorName,
      date: date ?? this.date,
      diagnosis: diagnosis ?? this.diagnosis,
      medicines: medicines ?? this.medicines,
      quantity: quantity ?? this.quantity,
      ownerName: ownerName ?? this.ownerName,
    );
  }
}
