class CabinetItemTransaction {
  final String id;
  final String medicineId;
  final String? userName; // Who performed it
  final String type; // 'add', 'refill', 'consume', 'adjust', 'delete'
  final int quantityDelta;
  final DateTime createdAt;
  final String? notes;

  const CabinetItemTransaction({
    required this.id,
    required this.medicineId,
    this.userName,
    required this.type,
    required this.quantityDelta,
    required this.createdAt,
    this.notes,
  });
}
