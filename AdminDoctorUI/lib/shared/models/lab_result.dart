class LabResult {
  final String id;
  final String testName;
  final String result;
  final DateTime date;
  final String notes;

  const LabResult({
    required this.id,
    required this.testName,
    required this.result,
    required this.date,
    this.notes = '',
  });
}
