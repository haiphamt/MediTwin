import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/medicine_model.dart';
import '../../domain/models/prescription_model.dart';
import '../../domain/models/cabinet_item_transaction.dart';
import '../../domain/repositories/medicine_repository.dart';
import 'mock_medicine_repository.dart';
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

  static final MockMedicineRepositoryImpl _sharedFallback =
      MockMedicineRepositoryImpl();
  MockMedicineRepositoryImpl get _fallback => _sharedFallback;
  static final Set<String> _takenOccurrences = {};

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
          final payload = jsonDecode(utf8.decode(base64Url.decode(normalized)))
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
      authSession.clear();
      return [];
    }
    try {
      final uri = Uri.parse(
        '${FirebaseSessionService.apiUrl}/sync/pull?profileID=$profileId&cursor=0&limit=100',
      );
      final response = await _client.get(
        uri,
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 401) {
        authSession.clear();
        return [];
      }
      if (response.statusCode != 200) {
        return [];
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return (data['data'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (e) {
      debugPrint('RemoteMedicineRepository pull error: $e');
      return [];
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
    final response = await _client.post(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'deviceId': deviceId,
        'mutations': mutations,
      }),
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode == 401) {
      authSession.clear();
      throw StateError('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.');
    }
    if (response.statusCode != 200) {
      throw StateError(
        'Lỗi gửi cập nhật đến máy chủ: (${response.statusCode}) ${response.body}',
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
        final time = payload['local_time'] as String?;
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
    if (result.isEmpty) {
      return _fallback.getMedicines();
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
    if (result.isEmpty) {
      return _fallback.getPrescriptions();
    }
    return result;
  }

  @override
  Future<void> addMedicine(MedicineModel medicine) async {
    await _fallback.addMedicine(medicine);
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

      if (medicine.type == MedicineType.prescription && medicine.prescriptionId != null) {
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
          'prescription_item_id': medicine.type == MedicineType.prescription ? medicine.id : null,
          'source_type': medicine.type == MedicineType.prescription ? 'prescription' : 'self_purchased',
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
      final start = medicine.startDate ?? DateTime(today.year, today.month, today.day);
      final end = medicine.endDate ??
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
          'status': (medicine.reminderTimes?.isNotEmpty ?? false) ? 'active' : 'paused',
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
    } catch (e) {
      debugPrint('RemoteMedicineRepository addMedicine sync error: $e');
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
    await _fallback.updateMedicine(medicine);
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
    final start = medicine.startDate ?? DateTime(today.year, today.month, today.day);
    final end = medicine.endDate ??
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
        'status': (medicine.reminderTimes?.isNotEmpty ?? false) ? 'active' : 'paused',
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

    try {
      await _sendBatch(mutations);
    } catch (e) {
      debugPrint('RemoteMedicineRepository updateMedicine sync error: $e');
    }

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
    await _fallback.updateQuantity(id, delta);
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
            'movement_type': delta > 0 ? 'receive' : 'adjustment',
            'quantity_delta': delta,
            'reason': 'Điều chỉnh số lượng (Web)',
          },
        }
      ]);
    } catch (e) {
      debugPrint('RemoteMedicineRepository updateQuantity sync error: $e');
    }
  }

  @override
  Future<void> deleteMedicine(String id) async {
    await _fallback.deleteMedicine(id);
    try {
      await _sendBatch([
        {
          'mutationId': _uuid.v4(),
          'entityType': 'inventory.stock_lots',
          'entityId': id,
          'operation': 'update',
          'patch': {
            'profile_id': profileId,
            'deleted_at': _now,
          },
        }
      ]);
    } catch (e) {
      debugPrint('RemoteMedicineRepository deleteMedicine sync error: $e');
    }
  }

  @override
  Future<void> addPrescription(PrescriptionModel prescription) async {
    await _fallback.addPrescription(prescription);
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
    } catch (e) {
      debugPrint('RemoteMedicineRepository addPrescription sync error: $e');
    }
  }

  @override
  Future<void> deletePrescription(String id) async {
    await _fallback.deletePrescription(id);
    try {
      await _sendBatch([
        {
          'mutationId': _uuid.v4(),
          'entityType': 'medication.prescriptions',
          'entityId': id,
          'operation': 'update',
          'patch': {
            'profile_id': profileId,
            'deleted_at': _now,
          },
        }
      ]);
    } catch (e) {
      debugPrint('RemoteMedicineRepository deletePrescription sync error: $e');
    }
  }

  @override
  Future<void> updatePrescriptionQuantity(String id, int delta) async {
    await _fallback.updatePrescriptionQuantity(id, delta);
    try {
      await updateQuantity(id, delta);
    } catch (_) {}
  }

  @override
  Future<List<CabinetItemTransaction>> getTransactions(String medicineId) async {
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
              id: (record['entityId'] ?? payload['id']) as String? ?? _uuid.v4(),
              medicineId: medicineId,
              quantityDelta: delta,
              type: delta >= 0 ? 'add' : 'consume',
              notes: payload['reason'] as String?,
              createdAt: payload['created_at'] != null
                  ? DateTime.tryParse(payload['created_at'] as String) ?? DateTime.now()
                  : DateTime.now(),
            ),
          );
        }
      }
    }
    if (results.isEmpty) {
      return _fallback.getTransactions(medicineId);
    }
    results.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return results;
  }

  @override
  Future<void> addTransaction(CabinetItemTransaction tx) async {
    await _fallback.addTransaction(tx);
    try {
      await updateQuantity(tx.medicineId, tx.quantityDelta);
    } catch (_) {}
  }

  DateTime _parseTimeToday(String timeStr) {
    final now = DateTime.now();
    final parts = timeStr.split(':');
    final hour = int.tryParse(parts[0]) ?? 8;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return DateTime(now.year, now.month, now.day, hour, minute);
  }

  /// Helper for HomeReminders on Web
  Future<List<ReminderModel>> todayReminders() async {
    final medicines = await getMedicines();
    final reminders = <ReminderModel>[];
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    for (final m in medicines) {
      if (m.startDate != null) {
        final start = DateTime(m.startDate!.year, m.startDate!.month, m.startDate!.day);
        if (todayDate.isBefore(start)) continue;
      }
      if (m.endDate != null) {
        final end = DateTime(m.endDate!.year, m.endDate!.month, m.endDate!.day);
        if (todayDate.isAfter(end)) continue;
      }

      for (final t in (m.reminderTimes ?? <String>[]).toSet()) {
        final reminderId = '${m.id}_$t';
        final rawDosage = m.dosage?.trim() ?? '';
        final formattedDosage = rawDosage.isEmpty
            ? '1 ${m.unit ?? "viên"}'
            : (RegExp(r'^\d+(\.\d+)?$').hasMatch(rawDosage)
                ? '$rawDosage ${m.unit ?? "viên"}'
                : rawDosage);

        reminders.add(
          ReminderModel(
            id: reminderId,
            medicineId: m.id,
            medicineName: m.name,
            dosage: formattedDosage,
            time: _parseTimeToday(t),
            isTaken: _takenOccurrences.contains(reminderId),
          ),
        );
      }
    }
    return reminders;
  }

  Future<void> takeOccurrence(String id) async {
    _takenOccurrences.add(id);
  }
}
