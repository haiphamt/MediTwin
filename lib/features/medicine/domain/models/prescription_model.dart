
import 'medicine_model.dart';

class PrescriptionModel {
  final String id;
  final String doctorName;
  final DateTime date;
  final String diagnosis;
  final List<MedicineModel> medicines;

  const PrescriptionModel({
    required this.id,
    required this.doctorName,
    required this.date,
    required this.diagnosis,
    required this.medicines,
  });

  PrescriptionModel copyWith({
    String? id,
    String? doctorName,
    DateTime? date,
    String? diagnosis,
    List<MedicineModel>? medicines,
  }) {
    return PrescriptionModel(
      id: id ?? this.id,
      doctorName: doctorName ?? this.doctorName,
      date: date ?? this.date,
      diagnosis: diagnosis ?? this.diagnosis,
      medicines: medicines ?? this.medicines,
    );
  }
}
