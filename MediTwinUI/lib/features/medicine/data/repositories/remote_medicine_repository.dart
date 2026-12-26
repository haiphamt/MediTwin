import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/medicine_model.dart';
import '../../domain/models/prescription_model.dart';
import '../../domain/models/cabinet_item_transaction.dart';
import '../../domain/repositories/medicine_repository.dart';
import '../../../home/domain/models/reminder_model.dart';
import '../../../../core/auth/auth_session.dart';
import '../../../../core/notifications/firebase_session_service.dart';

/// Web & Online-First Medicine Repository that interacts directly with
/// the FastAPI Backend via /api/v1/sync/pull and /api/v1/sync/batch without SQLite.
class RemoteMedicineRepository implements MedicineRepository {
  final String userId;
  final String displayName;
  final String? serverProfileId;
  final http.Client _client;
  final _uuid = const Uuid();

  RemoteMedicineRepository({
    required this.userId,
    required this.displayName,
    this.serverProfileId,
    http.Client? client,
  }) : _client = client ?? http.Client();

  String get profileId =>
      serverProfileId ??
      const Uuid().v5(Uuid.NAMESPACE_URL, 'meditwin:profile:$userId');
  String get cabinetId =>
      const Uuid().v5(Uuid.NAMESPACE_URL, 'meditwin:cabinet:$userId');
  String get _now => DateTime.now().toUtc().toIso8601String();

  static final _reminderTime = RegExp(r'^([01]\d|2[0-3]):[0-5]\d');

  Future<String?> _getToken() async {
    return await authSession.validAccessToken() ??
        await FirebaseSessionService.accessToken();
  }

  String _getDeviceId(String? token) {
    if (token != null) {
      try {
        final parts = token.split('.');
        if (parts.length == 3) {
          final normalized = base64Url.normalize(parts[1]);
          final payload =
              jsonDecode(utf8.decode(base64Url.decode(normalized)))
                  as Map<String, dynamic>;
          if (payload['sid'] != null) {
            return payload['sid'] as String;
          }
        }
      } catch (_) {}
    }
    return const Uuid().v5(Uuid.NAMESPACE_URL, 'meditwin:device:$userId');
  }

  Future<List<Map<String, dynamic>>> _fetchPullRecords() async {
    final token = await _getToken();
    if (token == null) {
      throw StateError('Vui lòng đăng nhập lại.');
    }
    final records = <String, Map<String, dynamic>>{};
    var cursor = 0;
    while (true) {
      final uri = Uri.parse(
        '${FirebaseSessionService.apiUrl}/sync/pull?profileID=$profileId&cursor=$cursor&limit=100',
      );
      final response = await _client
          .get(uri, headers: {'Authorization': 'Bearer $token'})
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 401) {
        authSession.clear();
        throw StateError('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.');
      }
      if (response.statusCode != 200) {
        throw StateError(
          'Không tải được dữ liệu thuốc (${response.statusCode}).',
        );
      }
      final data =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      for (final value in data['data'] as List? ?? []) {
        final record = Map<String, dynamic>.from(value as Map);
        records['${record['entityType']}:${record['entityId']}'] = record;
      }
      if ((data['meta'] as Map?)?['hasMore'] != true) {
        return records.values.toList();
      }
      final next = (data['meta'] as Map)['cursor'] as int;
      if (next <= cursor) throw StateError('Con trỏ đồng bộ không hợp lệ.');
      cursor = next;
    }
  }

  Future<void> _sendBatch(List<Map<String, dynamic>> mutations) async {
    if (mutations.isEmpty) return;
    final token = await _getToken();
    if (token == null) {
      authSession.clear();
      throw StateError('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.');
    }
    final deviceId = _getDeviceId(token);
    final uri = Uri.parse('${FirebaseSessionService.apiUrl}/sync/batch');
    final response = await _client
        .post(
          uri,
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'deviceId': deviceId, 'mutations': mutations}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 401) {
      authSession.clear();
      throw StateError('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.');
    }
    if (response.statusCode != 200) {
      throw StateError(
        'Lỗi gửi cập nhật đến máy chủ (${response.statusCode}).',
      );
    }
    final results =
        (jsonDecode(utf8.decode(response.bodyBytes)) as Map)['data'] as List;
    if (results.isEmpty ||
        results.any((r) => (r as Map)['status'] != 'applied')) {
      throw StateError(
        'Thay đổi chưa được lưu. Vui lòng tải lại và kiểm tra đồng bộ.',
      );
    }
  }

  @override
  Future<List<MedicineModel>> getMedicines() async {
    final records = await _fetchPullRecords();
    final prefs = await SharedPreferences.getInstance();

    final stockLots = <String, Map<String, dynamic>>{};
    final stockTotals = <String, num>{};
    final scheduleRules = <String, Map<String, dynamic>>{};
    final scheduleTimes = <String, List<String>>{};
    final prescriptionItems = <String, Map<String, dynamic>>{};

    for (final record in records) {
      if (record['operation'] == 'delete') continue;
      final type = record['entityType'] as String?;
      final payload = Map<String, dynamic>.from(
        (record['payload'] ?? record['patch'] ?? {}) as Map,
      );
      final id = (record['entityId'] ?? payload['id']) as String?;
      if (id == null) continue;

      if (type == 'inventory.stock_lots') {
        if (payload['deleted_at'] == null) {
          stockLots[id] = payload;
        } else {
          stockLots.remove(id);
        }
      } else if (type == 'inventory.stock_movements') {
        final lotId = payload['stock_lot_id'] as String?;
        final delta = (payload['quantity_delta'] as num?) ?? 0;
        if (lotId != null) {
          stockTotals[lotId] = (stockTotals[lotId] ?? 0) + delta;
        }
      } else if (type == 'medication.schedule_rules') {
        if (payload['deleted_at'] == null) {
          scheduleRules[id] = payload;
        } else {
          scheduleRules.remove(id);
        }
      } else if (type == 'medication.schedule_times') {
        final schedId = payload['schedule_id'] as String?;
        final time = _reminderTime.stringMatch(
          payload['local_time'] as String? ?? '',
        );
        if (schedId != null && time != null && payload['deleted_at'] == null) {
          final list = scheduleTimes[schedId] ??= [];
          if (!list.contains(time)) {
            list.add(time);
          }
        }
      } else if (type == 'medication.prescription_items') {
        prescriptionItems[id] = payload;
      }
    }

    final result = <MedicineModel>[];
    for (final entry in stockLots.entries) {
      final id = entry.key;
      final lot = entry.value;
      final schedule = scheduleRules[id];
      final times = (scheduleTimes[id] ?? [])..sort();
      final rxItem = prescriptionItems[lot['prescription_item_id'] ?? id];

      final metaRaw = prefs.getString('medicine-ui:$userId:$id') ?? '{}';
      final meta = (jsonDecode(metaRaw) as Map<String, dynamic>?) ?? {};

      result.add(
        MedicineModel(
          id: id,
          name: lot['drug_name_snapshot'] as String? ?? 'Thuốc',
          type: lot['source_type'] == 'prescription'
              ? MedicineType.prescription
              : MedicineType.otc,
          prescriptionId: rxItem?['prescription_id'] as String?,
          quantity: (stockTotals[id] ?? 0).toInt(),
          unit: lot['unit'] as String? ?? 'viên',
          dosage: '${schedule?['dose_amount'] ?? 1}',
          reminderTimes: times,
          startDate: schedule?['start_date'] != null
              ? DateTime.tryParse(schedule!['start_date'] as String)
              : null,
          endDate: schedule?['end_date'] != null
              ? DateTime.tryParse(schedule!['end_date'] as String)
              : null,
          mealTiming: switch (schedule?['meal_relation']) {
            'before' => MealTiming.before,
            'after' => MealTiming.after,
            'during' => MealTiming.withMeal,
            _ => MealTiming.none,
          },
          photoPath: meta['photoPath'] as String?,
          colorHex: meta['colorHex'] as String?,
          note: meta['note'] as String?,
          isUnknownName: meta['isUnknownName'] as bool?,
          shape: meta['shape'] == null
              ? null
              : MedicineShape.values.byName(meta['shape'] as String),
        ),
      );
    }
    return result;
  }

  @override
  Future<List<PrescriptionModel>> getPrescriptions() async {
    final records = await _fetchPullRecords();
    final prescriptions = <String, Map<String, dynamic>>{};
    final rxItems = <String, List<Map<String, dynamic>>>{};
    final medicines = await getMedicines();
    final medMap = {for (final m in medicines) m.id: m};

    for (final record in records) {
      final type = record['entityType'] as String?;
      final payload = Map<String, dynamic>.from(
        (record['payload'] ?? record['patch'] ?? {}) as Map,
      );
      final id = (record['entityId'] ?? payload['id']) as String?;
      if (id == null) continue;

      if (type == 'medication.prescriptions') {
        if (payload['deleted_at'] == null) {
          prescriptions[id] = payload;
        } else {
          prescriptions.remove(id);
        }
      } else if (type == 'medication.prescription_items') {
        final rxId = payload['prescription_id'] as String?;
        if (rxId != null) {
          (rxItems[rxId] ??= []).add(payload);
        }
      }
    }

    final result = <PrescriptionModel>[];
    for (final entry in prescriptions.entries) {
      final id = entry.key;
      final rx = entry.value;
      final items = rxItems[id] ?? [];
      final rxMeds = items.map((item) {
        final itemId = item['id'] as String;
        return medMap[itemId] ??
            MedicineModel(
              id: itemId,
              name: item['drug_name_snapshot'] as String? ?? 'Thuốc',
              type: MedicineType.prescription,
              prescriptionId: id,
              dosage: '${item['dose_amount'] ?? 1}',
              unit: item['dose_unit'] as String? ?? 'viên',
            );
      }).toList();

      result.add(
        PrescriptionModel(
          id: id,
          title: rx['title'] as String?,
          diagnosis: rx['diagnosis'] as String? ?? 'Đơn thuốc',
          doctorName: rx['doctor_name'] as String? ?? 'Bác sĩ',
          date: rx['created_at'] != null
              ? DateTime.tryParse(rx['created_at'] as String) ?? DateTime.now()
              : DateTime.now(),
          medicines: rxMeds,
        ),
      );
    }
    return result;
  }

  @override
  Future<void> addMedicine(MedicineModel medicine) async {
    try {
      final mutations = <Map<String, dynamic>>[];

      // Ensure personal cabinet exists
      mutations.add({
        'mutationId': _uuid.v4(),
        'entityType': 'inventory.cabinets',
        'entityId': cabinetId,
        'operation': 'insert',
        'patch': {
          'profile_id': profileId,
          'name': 'Tủ thuốc cá nhân',
          'cabinet_type': 'personal',
        },
      });

      if (medicine.type == MedicineType.prescription &&
          medicine.prescriptionId != null) {
        mutations.add({
          'mutationId': _uuid.v4(),
          'entityType': 'medication.prescriptions',
          'entityId': medicine.prescriptionId!,
          'operation': 'insert',
          'patch': {
            'profile_id': profileId,
            'diagnosis': medicine.prescriptionId!,
            'status': 'active',
            'verified_at': _now,
          },
        });
        mutations.add({
          'mutationId': _uuid.v4(),
          'entityType': 'medication.prescription_items',
          'entityId': medicine.id,
          'operation': 'insert',
          'patch': {
            'profile_id': profileId,
            'prescription_id': medicine.prescriptionId,
            'is_custom_drug': true,
            'drug_name_snapshot': medicine.name,
            'dose_amount': double.tryParse(medicine.dosage ?? '1') ?? 1.0,
            'dose_unit': medicine.unit ?? 'viên',
          },
        });
      }

      mutations.add({
        'mutationId': _uuid.v4(),
        'entityType': 'inventory.stock_lots',
        'entityId': medicine.id,
        'operation': 'insert',
        'patch': {
          'profile_id': profileId,
          'cabinet_id': cabinetId,
          'is_custom_drug': true,
          'drug_name_snapshot': medicine.name,
          'unit': medicine.unit ?? 'viên',
          'prescription_item_id': medicine.type == MedicineType.prescription
              ? medicine.id
              : null,
          'source_type': medicine.type == MedicineType.prescription
              ? 'prescription'
              : 'self_purchased',
        },
      });

      if ((medicine.quantity ?? 0) > 0) {
        mutations.add({
          'mutationId': _uuid.v4(),
          'entityType': 'inventory.stock_movements',
          'entityId': _uuid.v4(),
          'operation': 'insert',
          'patch': {
            'profile_id': profileId,
            'stock_lot_id': medicine.id,
            'movement_type': 'receive',
            'quantity_delta': medicine.quantity ?? 0,
            'reason': 'Thêm thuốc vào tủ (Web)',
          },
        });
      }

      final today = DateTime.now();
      final start =
          medicine.startDate ?? DateTime(today.year, today.month, today.day);
      final end =
          medicine.endDate ??
          (medicine.duration == null
              ? null
              : start.add(Duration(days: medicine.duration! - 1)));

      mutations.add({
        'mutationId': _uuid.v4(),
        'entityType': 'medication.schedule_rules',
        'entityId': medicine.id,
        'operation': 'insert',
        'patch': {
          'profile_id': profileId,
          'cabinet_item_id': medicine.id,
          'drug_name_snapshot': medicine.name,
          'dose_amount': double.tryParse(medicine.dosage ?? '1') ?? 1.0,
          'dose_unit': medicine.unit ?? 'viên',
          'recurrence_type': 'daily',
          'meal_relation': switch (medicine.mealTiming) {
            MealTiming.before => 'before',
            MealTiming.after => 'after',
            MealTiming.withMeal => 'during',
            _ => 'independent',
          },
          'start_date': start.toIso8601String().substring(0, 10),
          'end_date': end?.toIso8601String().substring(0, 10),
          'timezone': 'Asia/Ho_Chi_Minh',
          'status': (medicine.reminderTimes?.isNotEmpty ?? false)
              ? 'active'
              : 'paused',
        },
      });

      for (final time in (medicine.reminderTimes ?? <String>[]).toSet()) {
        if (RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(time)) {
          mutations.add({
            'mutationId': _uuid.v4(),
            'entityType': 'medication.schedule_times',
            'entityId': _uuid.v4(),
            'operation': 'insert',
            'patch': {
              'profile_id': profileId,
              'schedule_id': medicine.id,
              'local_time': time,
            },
          });
        }
      }

      await _sendBatch(mutations);
    } catch (_) {
      rethrow;
    }

    // Save presentation metadata
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'medicine-ui:$userId:${medicine.id}',
      jsonEncode({
        'photoPath': medicine.photoPath,
        'colorHex': medicine.colorHex,
        'note': medicine.note,
        'isUnknownName': medicine.isUnknownName,
        'shape': medicine.shape?.name,
      }),
    );
  }

  @override
  Future<void> updateMedicine(MedicineModel medicine) async {
    final desiredTimes = (medicine.reminderTimes ?? []).toSet();
    if (desiredTimes.any((time) => _reminderTime.stringMatch(time) != time)) {
      throw ArgumentError('Giờ nhắc không hợp lệ');
    }
    final records = await _fetchPullRecords();
    final mutations = <Map<String, dynamic>>[];

    mutations.add({
      'mutationId': _uuid.v4(),
      'entityType': 'inventory.stock_lots',
      'entityId': medicine.id,
      'operation': 'update',
      'patch': {
        'profile_id': profileId,
        'drug_name_snapshot': medicine.name,
        'unit': medicine.unit ?? 'viên',
      },
    });

    final today = DateTime.now();
    final start =
        medicine.startDate ?? DateTime(today.year, today.month, today.day);
    final end =
        medicine.endDate ??
        (medicine.duration == null
            ? null
            : start.add(Duration(days: medicine.duration! - 1)));

    mutations.add({
      'mutationId': _uuid.v4(),
      'entityType': 'medication.schedule_rules',
      'entityId': medicine.id,
      'operation': 'update',
      'patch': {
        'profile_id': profileId,
        'drug_name_snapshot': medicine.name,
        'dose_amount': double.tryParse(medicine.dosage ?? '1') ?? 1.0,
        'dose_unit': medicine.unit ?? 'viên',
        'meal_relation': switch (medicine.mealTiming) {
          MealTiming.before => 'before',
          MealTiming.after => 'after',
          MealTiming.withMeal => 'during',
          _ => 'independent',
        },
        'start_date': start.toIso8601String().substring(0, 10),
        'end_date': end?.toIso8601String().substring(0, 10),
        'status': desiredTimes.isNotEmpty ? 'active' : 'paused',
      },
    });

    final existingTimes = <String>{};
    for (final record in records) {
      if (record['entityType'] != 'medication.schedule_times' ||
          record['operation'] == 'delete') {
        continue;
      }
      final payload = record['payload'] as Map?;
      if (payload?['schedule_id'] != medicine.id ||
          payload?['deleted_at'] != null) {
        continue;
      }
      final time = _reminderTime.stringMatch(
        payload?['local_time'] as String? ?? '',
      );
      if (desiredTimes.contains(time) && existingTimes.add(time!)) continue;
      mutations.add({
        'mutationId': _uuid.v4(),
        'entityType': 'medication.schedule_times',
        'entityId': record['entityId'],
        'operation': 'delete',
        'baseVersion': record['rowVersion'],
        'patch': {'profile_id': profileId, 'schedule_id': medicine.id},
      });
    }
    for (final time in desiredTimes.difference(existingTimes)) {
      mutations.add({
        'mutationId': _uuid.v4(),
        'entityType': 'medication.schedule_times',
        'entityId': _uuid.v4(),
        'operation': 'insert',
        'patch': {
          'profile_id': profileId,
          'schedule_id': medicine.id,
          'local_time': time,
        },
      });
    }
    await _sendBatch(mutations);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'medicine-ui:$userId:${medicine.id}',
      jsonEncode({
        'photoPath': medicine.photoPath,
        'colorHex': medicine.colorHex,
        'note': medicine.note,
        'isUnknownName': medicine.isUnknownName,
        'shape': medicine.shape?.name,
      }),
    );
  }

  @override
  Future<void> updateQuantity(String id, int delta) async {
    if (delta == 0) return;
    try {
      await _sendBatch([
        {
          'mutationId': _uuid.v4(),
          'entityType': 'inventory.stock_movements',
          'entityId': _uuid.v4(),
          'operation': 'insert',
          'patch': {
            'profile_id': profileId,
            'stock_lot_id': id,
            'movement_type': delta > 0 ? 'receive' : 'adjust',
            'quantity_delta': delta,
            'reason': 'Điều chỉnh số lượng (Web)',
          },
        },
      ]);
    } catch (_) {
      rethrow;
    }
  }

  @override
  Future<void> deleteMedicine(String id) async {
    final records = await _fetchPullRecords();
    final rule = records
        .where(
          (record) =>
              record['entityId'] == id &&
              record['entityType'] == 'medication.schedule_rules' &&
              record['operation'] != 'delete' &&
              (record['payload'] as Map?)?['deleted_at'] == null,
        )
        .firstOrNull;
    await _sendBatch([
      {
        'mutationId': _uuid.v4(),
        'entityType': 'inventory.stock_lots',
        'entityId': id,
        'operation': 'delete',
        'patch': {'profile_id': profileId},
      },
      if (rule != null)
        {
          'mutationId': _uuid.v4(),
          'entityType': 'medication.schedule_rules',
          'entityId': id,
          'operation': 'delete',
          'baseVersion': rule['rowVersion'],
          'patch': {'profile_id': profileId},
        },
    ]);
  }

  @override
  Future<void> addPrescription(PrescriptionModel prescription) async {
    try {
      final mutations = <Map<String, dynamic>>[];

      mutations.add({
        'mutationId': _uuid.v4(),
        'entityType': 'medication.prescriptions',
        'entityId': prescription.id,
        'operation': 'insert',
        'patch': {
          'profile_id': profileId,
          'diagnosis': prescription.diagnosis,
          'status': 'active',
          'verified_at': _now,
        },
      });

      for (final medicine in prescription.medicines) {
        mutations.add({
          'mutationId': _uuid.v4(),
          'entityType': 'medication.prescription_items',
          'entityId': medicine.id,
          'operation': 'insert',
          'patch': {
            'profile_id': profileId,
            'prescription_id': prescription.id,
            'is_custom_drug': true,
            'drug_name_snapshot': medicine.name,
            'dose_amount': double.tryParse(medicine.dosage ?? '1') ?? 1.0,
            'dose_unit': medicine.unit ?? 'viên',
          },
        });

        mutations.add({
          'mutationId': _uuid.v4(),
          'entityType': 'inventory.stock_lots',
          'entityId': medicine.id,
          'operation': 'insert',
          'patch': {
            'profile_id': profileId,
            'cabinet_id': cabinetId,
            'is_custom_drug': true,
            'drug_name_snapshot': medicine.name,
            'unit': medicine.unit ?? 'viên',
            'prescription_item_id': medicine.id,
            'source_type': 'prescription',
          },
        });

        if ((medicine.quantity ?? 0) > 0) {
          mutations.add({
            'mutationId': _uuid.v4(),
            'entityType': 'inventory.stock_movements',
            'entityId': _uuid.v4(),
            'operation': 'insert',
            'patch': {
              'profile_id': profileId,
              'stock_lot_id': medicine.id,
              'movement_type': 'receive',
              'quantity_delta': medicine.quantity ?? 0,
              'reason': 'Nhập thuốc theo đơn (Web)',
            },
          });
        }
      }

      await _sendBatch(mutations);
    } catch (_) {
      rethrow;
    }
  }

  @override
  Future<void> deletePrescription(String id) async {
    try {
      await _sendBatch([
        {
          'mutationId': _uuid.v4(),
          'entityType': 'medication.prescriptions',
          'entityId': id,
          'operation': 'update',
          'patch': {'profile_id': profileId, 'deleted_at': _now},
        },
      ]);
    } catch (_) {
      rethrow;
    }
  }

  @override
  Future<void> updatePrescriptionQuantity(String id, int delta) async {
    try {
      await updateQuantity(id, delta);
    } catch (_) {
      rethrow;
    }
  }

  @override
  Future<List<CabinetItemTransaction>> getTransactions(
    String medicineId,
  ) async {
    final records = await _fetchPullRecords();
    final results = <CabinetItemTransaction>[];
    for (final record in records) {
      if (record['entityType'] == 'inventory.stock_movements') {
        final payload = Map<String, dynamic>.from(
          (record['payload'] ?? record['patch'] ?? {}) as Map,
        );
        if (payload['stock_lot_id'] == medicineId) {
          final delta = (payload['quantity_delta'] as num?)?.toInt() ?? 0;
          results.add(
            CabinetItemTransaction(
              id:
                  (record['entityId'] ?? payload['id']) as String? ??
                  _uuid.v4(),
              medicineId: medicineId,
              quantityDelta: delta,
              type: delta >= 0 ? 'add' : 'consume',
              notes: payload['reason'] as String?,
              createdAt: payload['created_at'] != null
                  ? DateTime.tryParse(payload['created_at'] as String) ??
                        DateTime.now()
                  : DateTime.now(),
            ),
          );
        }
      }
    }
    results.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return results;
  }

  @override
  Future<void> addTransaction(CabinetItemTransaction tx) async {
    try {
      await updateQuantity(tx.medicineId, tx.quantityDelta);
    } catch (_) {
      rethrow;
    }
  }

  Future<List<ReminderModel>> todayReminders() async {
    final token = await _getToken();
    if (token == null) throw StateError('Vui lòng đăng nhập lại.');
    final response = await _client
        .get(
          Uri.parse(
            '${FirebaseSessionService.apiUrl}/medications/today',
          ).replace(
            queryParameters: {
              'profileID': profileId,
              'timezone': 'Asia/Ho_Chi_Minh',
            },
          ),
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw StateError(
        'Không tải được lịch uống thuốc (${response.statusCode}).',
      );
    }
    final rows =
        (jsonDecode(utf8.decode(response.bodyBytes)) as Map)['data'] as List;
    return rows
        .map(
          (r) => ReminderModel(
            id: r['id'] as String,
            medicineId: r['medicineId'] as String,
            medicineName: r['medicineName'] as String,
            dosage: r['dosage'] as String,
            time: DateTime.parse(r['time'] as String).toLocal(),
            isTaken: r['isTaken'] as bool,
          ),
        )
        .toList();
  }

  Future<void> takeOccurrence(String id) async {
    await _sendBatch([
      {
        'mutationId': _uuid.v4(),
        'entityType': 'medication.record_intake',
        'entityId': id,
        'operation': 'command',
        'baseVersion': 0,
        'patch': {
          'profile_id': profileId,
          'occurrence_id': id,
          'action': 'taken',
        },
      },
    ]);
  }
}
