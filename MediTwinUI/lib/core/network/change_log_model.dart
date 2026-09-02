class ChangeLogModel {
  final String id;
  final String tableName;
  final String recordId;
  final String op; // 'insert', 'update', 'delete'
  final String? fieldName;
  final String? oldValue;
  final String? newValue;
  final DateTime changedAt;
  final String syncStatus; // 'pending', 'synced', 'conflict'
  final String? syncBatchId; // From Proposal #3

  const ChangeLogModel({
    required this.id,
    required this.tableName,
    required this.recordId,
    required this.op,
    this.fieldName,
    this.oldValue,
    this.newValue,
    required this.changedAt,
    this.syncStatus = 'pending',
    this.syncBatchId,
  });

  ChangeLogModel copyWith({
    String? id,
    String? tableName,
    String? recordId,
    String? op,
    String? fieldName,
    String? oldValue,
    String? newValue,
    DateTime? changedAt,
    String? syncStatus,
    String? syncBatchId,
  }) {
    return ChangeLogModel(
      id: id ?? this.id,
      tableName: tableName ?? this.tableName,
      recordId: recordId ?? this.recordId,
      op: op ?? this.op,
      fieldName: fieldName ?? this.fieldName,
      oldValue: oldValue ?? this.oldValue,
      newValue: newValue ?? this.newValue,
      changedAt: changedAt ?? this.changedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      syncBatchId: syncBatchId ?? this.syncBatchId,
    );
  }
}
