class Prescription {
  final String id;
  final String patientId;
  final String doctorId;
  final DateTime createdAt;
  final List<String> medications;
  final String notes;

  const Prescription({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.createdAt,
    required this.medications,
    this.notes = '',
  });
}
