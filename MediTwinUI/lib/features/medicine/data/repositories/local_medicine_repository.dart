import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:uuid/uuid.dart';

import '../../../../core/database/local_database.dart';
import '../../domain/models/cabinet_item_transaction.dart';
import '../../domain/models/medicine_model.dart';
import '../../domain/models/prescription_model.dart';
import '../../domain/repositories/medicine_repository.dart';
import '../../../home/domain/models/reminder_model.dart';
import '../../../home/domain/models/adherence_summary.dart';

/// Personal cabinet: canonical inventory, schedules and mutation outbox in SQLite.
/// Presentation metadata (colour/photo) stays in preferences, without schema changes.
class LocalMedicineRepository implements MedicineRepository {
  final String userId;
  final String displayName;
  final LocalDatabase localDatabase;
  final String? serverProfileId;
  final _uuid = const Uuid();
  Future<void>? _ready;

  LocalMedicineRepository({
    required this.userId,
    required this.displayName,
    LocalDatabase? database,
    this.serverProfileId,
  }) : localDatabase = database ?? LocalDatabase.instance;

  String get profileId =>
      serverProfileId ??
      const Uuid().v5(Uuid.NAMESPACE_URL, 'meditwin:profile:$userId');
  String get cabinetId =>
      const Uuid().v5(Uuid.NAMESPACE_URL, 'meditwin:cabinet:$userId');
  String get _now => DateTime.now().toUtc().toIso8601String();

  Future<Database> get _db async {
    await (_ready ??= _initialize());
    return localDatabase.database;
  }

  Future<void> _initialize() async {
    final db = await localDatabase.database;
    final prefs = await SharedPreferences.getInstance();
    await db.transaction((tx) async {
      final identity = await tx.query('app_identity');
      await tx.insert('app_identity', {
        'singleton_id': 1,
        'user_id': userId,
        'device_id':
            prefs.getString('push-device-id:$userId') ??
            (identity.isNotEmpty && identity.first['user_id'] == userId
                ? identity.first['device_id']
                : (prefs.getString('push-device-id') ?? _uuid.v4())),
        'updated_at': _now,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      if ((await tx.query(
        'profiles',
        where: 'id = ?',
        whereArgs: [profileId],
      )).isEmpty) {
        await tx.insert('profiles', {
          'id': profileId,
          'owner_user_id': userId,
          'profile_type': 'self',
          'display_name': displayName,
          'updated_at': _now,
        });
      }
      if ((await tx.query(
        'cabinets',
        where: 'id = ?',
        whereArgs: [cabinetId],
      )).isEmpty) {
        await tx.insert('cabinets', {
          'id': cabinetId,
          'profile_id': profileId,
          'name': 'Tủ thuốc cá nhân',
          'cabinet_type': 'personal',
          'updated_at': _now,
        });
      }
    });
  }

  Future<void> _requireLot(DatabaseExecutor tx, String id) async {
    final rows = await tx.query(
      'stock_lots',
      where: 'id = ? AND cabinet_id = ? AND deleted_at IS NULL',
      whereArgs: [id, cabinetId],
    );
    if (rows.isEmpty) {
      throw StateError('Không tìm thấy thuốc trong tủ cá nhân của bạn');
    }
  }

  Future<void> _movement(
    DatabaseExecutor tx,
    String id,
    num delta,
    String type, {
    String? reason,
    String? intakeId,
  }) async {
    if (delta == 0) return;
    final identity = (await tx.query('app_identity')).single;
    await tx.insert('stock_movements', {
      'id': _uuid.v4(),
      'profile_id': profileId,
      'stock_lot_id': id,
      'movement_type': type,
      'quantity_delta': delta,
      'recorded_by_user_id': userId,
      'device_id': identity['device_id'],
      'mutation_id': _uuid.v4(),
      'created_at': _now,
      'reason': reason,
      'intake_event_id': intakeId,
    });
  }

  Future<void> _writeSchedule(
    DatabaseExecutor tx,
    MedicineModel medicine,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await tx.query(
      'schedule_rules',
      where: 'id = ?',
      whereArgs: [medicine.id],
    );
    final location = _scheduleZone(
      existing.firstOrNull?['timezone'] as String? ??
          prefs.getString('device-timezone'),
    );
    final today = tz.TZDateTime.now(location);
    final start =
        medicine.startDate ?? DateTime.utc(today.year, today.month, today.day);
    final end =
        medicine.endDate ??
        (medicine.duration == null
            ? null
            : start.add(Duration(days: medicine.duration! - 1)));
    final amount = double.tryParse(medicine.dosage ?? '1');
    if (amount == null || amount <= 0) {
      throw ArgumentError('Liều dùng phải lớn hơn 0');
    }
    final values = {
      'id': medicine.id,
      'profile_id': profileId,
      'prescription_item_id': medicine.type == MedicineType.prescription
          ? medicine.id
          : null,
      'drug_name_snapshot': medicine.name,
      'dose_amount': amount,
      'dose_unit': medicine.unit ?? 'viên',
      'recurrence_type': existing.firstOrNull?['recurrence_type'] ?? 'daily',
      'meal_relation': switch (medicine.mealTiming) {
        MealTiming.before => 'before',
        MealTiming.after => 'after',
        MealTiming.withMeal => 'during',
        _ => 'independent',
      },
      'start_date': start.toIso8601String().substring(0, 10),
      'end_date': end?.toIso8601String().substring(0, 10),
      'timezone': location.name,
      'status': (medicine.reminderTimes?.isNotEmpty ?? false)
          ? 'active'
          : 'paused',
      'updated_at': _now,
      'deleted_at': null,
    };
    if (existing.isEmpty) {
      await tx.insert('schedule_rules', values);
    } else {
      await tx.update(
        'schedule_rules',
        values,
        where: 'id = ?',
        whereArgs: [medicine.id],
      );
    }
    final newTimes = (medicine.reminderTimes ?? <String>[]).toSet();
    final existingTimes = await tx.query(
      'schedule_times',
      where: 'schedule_id = ? AND deleted_at IS NULL',
      whereArgs: [medicine.id],
    );
    for (final slot in existingTimes) {
      final time = (slot['local_time'] as String).substring(0, 5);
      if (newTimes.remove(time)) continue;
      await tx.update(
        'schedule_times',
        {'deleted_at': _now},
        where: 'id = ?',
        whereArgs: [slot['id']],
      );
    }
    for (final time in newTimes) {
      if (!RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(time)) {
        throw ArgumentError('Giờ nhắc không hợp lệ');
      }
      await tx.insert('schedule_times', {
        'id': _uuid.v4(),
        'profile_id': profileId,
        'schedule_id': medicine.id,
        'local_time': time,
        'updated_at': _now,
      });
    }
  }

  Future<void> _insertMedicine(
    DatabaseExecutor tx,
    MedicineModel medicine,
  ) async {
    if (medicine.familyId != null) {
      throw StateError('Tủ gia đình cần quyền quản lý được xác thực');
    }
    if (medicine.name.trim().isEmpty || (medicine.quantity ?? 0) < 0) {
      throw ArgumentError('Tên hoặc số lượng thuốc không hợp lệ');
    }
    if (medicine.type == MedicineType.prescription) {
      if (medicine.prescriptionId == null) {
        throw ArgumentError('Thuốc kê đơn phải thuộc một đơn thuốc');
      }
      final rx = await tx.query(
        'prescriptions',
        where: 'id = ? AND profile_id = ? AND deleted_at IS NULL',
        whereArgs: [medicine.prescriptionId, profileId],
      );
      if (rx.isEmpty) {
        await tx.insert('prescriptions', {
          'id': medicine.prescriptionId,
          'profile_id': profileId,
          'diagnosis': medicine.prescriptionId,
          'status': 'active',
          'verified_at': _now,
          'updated_at': _now,
        });
      }
      await tx.insert('prescription_items', {
        'id': medicine.id,
        'profile_id': profileId,
        'prescription_id': medicine.prescriptionId,
        'is_custom_drug': 1,
        'drug_name_snapshot': medicine.name,
        'dose_amount': double.tryParse(medicine.dosage ?? '1') ?? 1,
        'dose_unit': medicine.unit ?? 'viên',
        'updated_at': _now,
      });
    }
    await tx.insert('stock_lots', {
      'id': medicine.id,
      'profile_id': profileId,
      'cabinet_id': cabinetId,
      'is_custom_drug': 1,
      'drug_name_snapshot': medicine.name,
      'unit': medicine.unit ?? 'viên',
      'updated_at': _now,
      'prescription_item_id': medicine.type == MedicineType.prescription
          ? medicine.id
          : null,
      'source_type': medicine.type == MedicineType.prescription
          ? 'prescription'
          : 'self_purchased',
    });
    await _movement(
      tx,
      medicine.id,
      medicine.quantity ?? 0,
      'receive',
      reason: 'Thêm thuốc vào tủ',
    );
    await _writeSchedule(tx, medicine);
  }

  @override
  Future<List<MedicineModel>> getMedicines() async {
    final db = await _db;
    final rows = await db.rawQuery(
      '''SELECT l.*, c.quantity, s.dose_amount, s.meal_relation, s.start_date, s.end_date
      FROM stock_lots l JOIN current_stock c ON c.stock_lot_id = l.id
      LEFT JOIN schedule_rules s ON s.id = l.id
      WHERE l.cabinet_id = ? AND l.deleted_at IS NULL''',
      [cabinetId],
    );
    final prefs = await SharedPreferences.getInstance();
    final result = <MedicineModel>[];
    for (final row in rows) {
      final times = await db.query(
        'schedule_times',
        where: 'schedule_id = ? AND deleted_at IS NULL',
        whereArgs: [row['id']],
        orderBy: 'local_time',
      );
      final items = row['prescription_item_id'] == null
          ? <Map<String, Object?>>[]
          : await db.query(
              'prescription_items',
              where: 'id = ?',
              whereArgs: [row['prescription_item_id']],
            );
      final meta =
          jsonDecode(
                prefs.getString('medicine-ui:$userId:${row['id']}') ?? '{}',
              )
              as Map<String, dynamic>;
      result.add(
        MedicineModel(
          id: row['id'] as String,
          name: row['drug_name_snapshot'] as String,
          type: row['source_type'] == 'prescription'
              ? MedicineType.prescription
              : MedicineType.otc,
          prescriptionId: items.isEmpty
              ? null
              : items.first['prescription_id'] as String,
          quantity: (row['quantity'] as num).toInt(),
          unit: row['unit'] as String,
          dosage: '${row['dose_amount'] ?? 1}',
          reminderTimes: times
              .map((t) => (t['local_time'] as String).substring(0, 5))
              .toList(),
          startDate: row['start_date'] == null
              ? null
              : DateTime.parse(row['start_date'] as String),
          endDate: row['end_date'] == null
              ? null
              : DateTime.parse(row['end_date'] as String),
          mealTiming: switch (row['meal_relation']) {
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

  Future<void> _savePresentation(MedicineModel medicine) async {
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
  Future<void> addMedicine(MedicineModel medicine) async {
    final db = await _db;
    await db.transaction((tx) => _insertMedicine(tx, medicine));
    await _savePresentation(medicine);
  }

  @override
  Future<void> updateMedicine(MedicineModel medicine) async {
    final db = await _db;
    await db.transaction((tx) async {
      await _requireLot(tx, medicine.id);
      final current = (await tx.query(
        'current_stock',
        where: 'stock_lot_id = ?',
        whereArgs: [medicine.id],
      )).single;
      if ((medicine.quantity ?? 0) < 0) {
        throw ArgumentError('Tồn kho không được âm');
      }
      await tx.update(
        'stock_lots',
        {'drug_name_snapshot': medicine.name, 'unit': medicine.unit ?? 'viên'},
        where: 'id = ?',
        whereArgs: [medicine.id],
      );
      await _movement(
        tx,
        medicine.id,
        (medicine.quantity ?? 0) - (current['quantity'] as num).toInt(),
        'adjust',
        reason: 'Điều chỉnh tồn kho',
      );
      await _writeSchedule(tx, medicine);
      await _expandOccurrences(tx, DateTime.now(), scheduleId: medicine.id);
    });
    await _savePresentation(medicine);
  }

  @override
  Future<void> updateQuantity(String id, int delta) async {
    final db = await _db;
    await db.transaction((tx) async {
      await _requireLot(tx, id);
      final current = (await tx.query(
        'current_stock',
        where: 'stock_lot_id = ?',
        whereArgs: [id],
      )).single;
      if ((current['quantity'] as num) + delta < 0) {
        throw StateError('Không đủ thuốc trong tủ');
      }
      await _movement(
        tx,
        id,
        delta,
        delta > 0 ? 'receive' : 'consume',
        reason: 'Điều chỉnh từ tủ thuốc',
      );
    });
  }

  Future<void> _deleteMedicine(DatabaseExecutor tx, String id) async {
    await _requireLot(tx, id);
    await tx.update(
      'stock_lots',
      {'deleted_at': _now},
      where: 'id = ?',
      whereArgs: [id],
    );
    await tx.update(
      'schedule_rules',
      {'status': 'cancelled', 'deleted_at': _now},
      where: 'id = ?',
      whereArgs: [id],
    );
    await tx.update(
      'schedule_times',
      {'deleted_at': _now},
      where: 'schedule_id = ? AND deleted_at IS NULL',
      whereArgs: [id],
    );
    await tx.update(
      'dose_occurrences',
      {'status': 'cancelled'},
      where:
          'schedule_id = ? AND status = ? AND julianday(scheduled_for) > julianday(?)',
      whereArgs: [id, 'scheduled', _now],
    );
    await tx.update(
      'prescription_items',
      {'deleted_at': _now},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> deleteMedicine(String id) async {
    final db = await _db;
    await db.transaction((tx) => _deleteMedicine(tx, id));
  }

  @override
  Future<List<PrescriptionModel>> getPrescriptions() async {
    final prefs = await SharedPreferences.getInstance();
    final rows = await (await _db).query(
      'prescriptions',
      where: 'profile_id = ? AND deleted_at IS NULL',
      whereArgs: [profileId],
    );
    final medicines = await getMedicines();
    return rows
        .map(
          (r) => PrescriptionModel(
            id: r['id'] as String,
            doctorName: r['prescriber_name'] as String? ?? '',
            diagnosis: r['diagnosis'] as String? ?? '',
            date: DateTime.parse(
              r['prescribed_on'] as String? ?? r['updated_at'] as String,
            ),
            quantity: prefs.getInt('prescription-quantity-${r['id']}') ?? 1,
            medicines: medicines
                .where((m) => m.prescriptionId == r['id'])
                .toList(),
          ),
        )
        .toList();
  }

  @override
  Future<void> addPrescription(PrescriptionModel prescription) async {
    final db = await _db;
    await db.transaction((tx) async {
      await tx.insert('prescriptions', {
        'id': prescription.id,
        'profile_id': profileId,
        'prescriber_name': prescription.doctorName,
        'diagnosis': prescription.diagnosis,
        'prescribed_on': prescription.date.toIso8601String().substring(0, 10),
        'status': 'active',
        'verified_at': _now,
        'updated_at': _now,
      });
      for (final medicine in prescription.medicines) {
        await _insertMedicine(
          tx,
          medicine.copyWith(prescriptionId: prescription.id),
        );
      }
    });
    for (final medicine in prescription.medicines) {
      await _savePresentation(medicine);
    }
  }

  @override
  Future<void> deletePrescription(String id) async {
    final db = await _db;
    await db.transaction((tx) async {
      final rows = await tx.query(
        'prescriptions',
        where: 'id = ? AND profile_id = ? AND deleted_at IS NULL',
        whereArgs: [id, profileId],
      );
      if (rows.isEmpty) throw StateError('Không tìm thấy đơn thuốc của bạn');
      final meds = await tx.rawQuery(
        'SELECT l.id FROM stock_lots l JOIN prescription_items p ON p.id = l.prescription_item_id WHERE p.prescription_id = ? AND l.cabinet_id = ? AND l.deleted_at IS NULL',
        [id, cabinetId],
      );
      for (final medicine in meds) {
        await _deleteMedicine(tx, medicine['id'] as String);
      }
      await tx.update(
        'prescriptions',
        {'deleted_at': _now, 'status': 'archived'},
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  @override
  Future<void> updatePrescriptionQuantity(String id, int delta) async {
    final db = await _db;
    final prefs = await SharedPreferences.getInstance();
    final next = (prefs.getInt('prescription-quantity-$id') ?? 1) + delta;
    if (next < 1) throw ArgumentError('Số lượng đơn phải từ 1 trở lên');
    await db.transaction((tx) async {
      final owned = await tx.query(
        'prescriptions',
        where: 'id = ? AND profile_id = ? AND deleted_at IS NULL',
        whereArgs: [id, profileId],
      );
      if (owned.isEmpty) throw StateError('Không tìm thấy đơn thuốc của bạn');
      final lots = await tx.rawQuery(
        '''SELECT l.id, p.dose_amount FROM stock_lots l
        JOIN prescription_items p ON p.id = l.prescription_item_id
        WHERE p.prescription_id = ? AND l.cabinet_id = ? AND l.deleted_at IS NULL''',
        [id, cabinetId],
      );
      for (final lot in lots) {
        final change = delta * (lot['dose_amount'] as num);
        final stock = await tx.rawQuery(
          'SELECT COALESCE(SUM(quantity_delta), 0) AS stock FROM stock_movements WHERE stock_lot_id = ?',
          [lot['id']],
        );
        if ((stock.single['stock'] as num) + change < 0) {
          throw StateError('Không đủ tồn kho để giảm số lượng đơn');
        }
        await _movement(
          tx,
          lot['id'] as String,
          change,
          'adjust',
          reason: 'Điều chỉnh số lượng đơn thuốc',
        );
      }
    });
    await prefs.setInt('prescription-quantity-$id', next);
  }

  @override
  Future<List<CabinetItemTransaction>> getTransactions(
    String medicineId,
  ) async {
    final db = await _db;
    await _requireLot(db, medicineId);
    final rows = await db.query(
      'stock_movements',
      where: 'stock_lot_id = ? AND profile_id = ?',
      whereArgs: [medicineId, profileId],
      orderBy: 'created_at DESC',
    );
    return rows
        .map(
          (r) => CabinetItemTransaction(
            id: r['id'] as String,
            medicineId: medicineId,
            userName: displayName,
            type: r['movement_type'] as String,
            quantityDelta: (r['quantity_delta'] as num).toInt(),
            createdAt: DateTime.parse(r['created_at'] as String),
            notes: r['reason'] as String?,
          ),
        )
        .toList();
  }

  @override
  Future<void> addTransaction(CabinetItemTransaction transaction) async {
    await updateQuantity(transaction.medicineId, transaction.quantityDelta);
  }

  Future<void> expandOccurrences({DateTime? clock}) async {
    final db = await _db;
    final now = clock ?? DateTime.now();
    await db.transaction((tx) async {
      await _expandOccurrences(tx, now);
      final scheduled = await tx.rawQuery(
        '''SELECT o.id, o.scheduled_for, s.timezone
        FROM dose_occurrences o JOIN schedule_rules s ON s.id = o.schedule_id
        WHERE o.profile_id = ? AND o.status = 'scheduled' AND o.deleted_at IS NULL''',
        [profileId],
      );
      for (final dose in scheduled) {
        final zone = _scheduleZone(dose['timezone'] as String);
        final due = tz.TZDateTime.from(
          DateTime.parse(dose['scheduled_for'] as String),
          zone,
        );
        final end = tz.TZDateTime(zone, due.year, due.month, due.day, 23, 59);
        if (!now.isBefore(end)) {
          await tx.update(
            'dose_occurrences',
            {'status': 'missed'},
            where: 'id = ?',
            whereArgs: [dose['id']],
          );
        }
      }
    });
  }

  tz.Location _scheduleZone(String? name) {
    if (!tz.timeZoneDatabase.isInitialized) tzdata.initializeTimeZones();
    return tz.getLocation(name ?? 'Asia/Ho_Chi_Minh');
  }

  Future<void> _expandOccurrences(
    DatabaseExecutor tx,
    DateTime now, {
    String? scheduleId,
  }) async {
    final rules = await tx.query(
      'schedule_rules',
      where: scheduleId == null
          ? 'profile_id = ? AND status = ? AND deleted_at IS NULL'
          : 'profile_id = ? AND id = ?',
      whereArgs: [profileId, scheduleId ?? 'active'],
    );
    for (final rule in rules) {
      final id = rule['id'] as String;
      final zone = _scheduleZone(rule['timezone'] as String);
      final local = tz.TZDateTime.from(now, zone);
      final midnight = tz.TZDateTime(zone, local.year, local.month, local.day);
      final today = DateTime.utc(local.year, local.month, local.day);
      final start = DateTime.parse(
        rule['start_date'] as String,
      ).toIso8601String().substring(0, 10);
      final end = rule['end_date'] as String?;
      final slots = rule['status'] == 'active' && rule['deleted_at'] == null
          ? await tx.query(
              'schedule_times',
              where: 'schedule_id = ? AND deleted_at IS NULL',
              whereArgs: [id],
            )
          : <Map<String, Object?>>[];
      final times = slots
          .map(
            (slot) => (slot['local_time'] as String)
                .split(':')
                .map(int.parse)
                .toList(),
          )
          .toList();
      final weekdays =
          jsonDecode(rule['weekdays_json'] as String? ?? '[]') as List? ?? [];
      final occurrencesByDay = <DateTime, Set<DateTime>>{};

      Set<DateTime> instants(DateTime day) =>
          occurrencesByDay.putIfAbsent(day, () {
            final key = day.toIso8601String().substring(0, 10);
            if (key.compareTo(start) < 0 ||
                (end != null && key.compareTo(end) > 0)) {
              return {};
            }
            if (rule['recurrence_type'] == 'weekdays' &&
                !weekdays.contains(day.weekday)) {
              return {};
            }
            if (rule['recurrence_type'] == 'interval_days' &&
                day.difference(DateTime.parse('${start}T00:00:00Z')).inDays %
                        (rule['interval_days'] as int? ?? 1) !=
                    0) {
              return {};
            }
            return {
              for (final time in times)
                DateTime.fromMillisecondsSinceEpoch(
                  tz.TZDateTime(
                    zone,
                    day.year,
                    day.month,
                    day.day,
                    time[0],
                    time[1],
                    time.length > 2 ? time[2] : 0,
                  ).millisecondsSinceEpoch,
                  isUtc: true,
                ),
            };
          });

      final rows = await tx.query(
        'dose_occurrences',
        where: 'schedule_id = ? AND scheduled_for >= ?',
        whereArgs: [id, midnight.toUtc().toIso8601String()],
      );
      final existing = <DateTime>{};
      final reservedIds = <Object?>{};
      for (final row in rows) {
        reservedIds.add(row['id']);
        if (row['deleted_at'] != null) continue;
        final due = DateTime.parse(row['scheduled_for'] as String).toUtc();
        existing.add(due);
        if (!due.isAfter(now) ||
            !const {'scheduled', 'cancelled'}.contains(row['status'])) {
          continue;
        }
        final wall = tz.TZDateTime.from(due, zone);
        final status =
            instants(
              DateTime.utc(wall.year, wall.month, wall.day),
            ).contains(due)
            ? 'scheduled'
            : 'cancelled';
        if (row['status'] != status) {
          await tx.update(
            'dose_occurrences',
            {'status': status},
            where: 'id = ?',
            whereArgs: [row['id']],
          );
        }
      }
      for (var offset = 0; offset < 7; offset++) {
        for (final due in instants(today.add(Duration(days: offset)))) {
          if (existing.contains(due)) continue;
          final occurrenceId = _uuid.v5(
            Uuid.NAMESPACE_URL,
            'meditwin:dose:$id:${due.millisecondsSinceEpoch ~/ 1000}',
          );
          if (!reservedIds.add(occurrenceId)) continue;
          await tx.insert('dose_occurrences', {
            'id': occurrenceId,
            'profile_id': profileId,
            'schedule_id': id,
            'scheduled_for': due.toIso8601String(),
            'status': 'scheduled',
            'updated_at': _now,
          });
        }
      }
    }
  }

  Future<List<Map<String, Object?>>> pendingDoses() async {
    await expandOccurrences();
    return (await _db).rawQuery(
      '''SELECT o.*, s.drug_name_snapshot, s.dose_amount, s.dose_unit, s.meal_relation
      FROM dose_occurrences o JOIN schedule_rules s ON s.id = o.schedule_id
      WHERE o.profile_id = ? AND o.status = 'scheduled' AND o.deleted_at IS NULL
        AND s.status = 'active' AND s.deleted_at IS NULL ORDER BY o.scheduled_for''',
      [profileId],
    );
  }

  Future<List<ReminderModel>> todayReminders() async {
    await expandOccurrences();
    final rows = await (await _db).rawQuery(
      '''SELECT o.*, s.drug_name_snapshot, s.dose_amount, s.dose_unit
      FROM dose_occurrences o JOIN schedule_rules s ON s.id = o.schedule_id
      WHERE o.profile_id = ? AND o.deleted_at IS NULL AND s.deleted_at IS NULL
        AND o.status <> 'cancelled' ORDER BY o.scheduled_for''',
      [profileId],
    );
    final today = DateTime.now();
    return rows
        .where((r) {
          final date = DateTime.parse(r['scheduled_for'] as String).toLocal();
          return date.year == today.year &&
              date.month == today.month &&
              date.day == today.day;
        })
        .map(
          (r) => ReminderModel(
            id: r['id'] as String,
            medicineId: r['schedule_id'] as String,
            medicineName: r['drug_name_snapshot'] as String,
            dosage: '${r['dose_amount']} ${r['dose_unit']}',
            time: DateTime.parse(r['scheduled_for'] as String).toLocal(),
            isTaken: r['status'] == 'taken' || r['status'] == 'taken_late',
          ),
        )
        .toList();
  }

  Future<AdherenceSummary> adherenceSummary({DateTime? clock}) async {
    await expandOccurrences(clock: clock);
    final db = await _db;
    return db.transaction((tx) async {
      final occurrences = await tx.query(
        'dose_occurrences',
        where: 'profile_id = ? AND deleted_at IS NULL',
        whereArgs: [profileId],
      );
      final events = await tx.query(
        'intake_events',
        where: 'profile_id = ?',
        whereArgs: [profileId],
      );
      final pending = await tx.rawQuery(
        '''SELECT 1 FROM mutation_queue
        WHERE status <> 'applied' AND (json_extract(payload, '\$.profile_id') = ?
        OR (entity_type = 'health.profiles' AND entity_id = ?)) LIMIT 1''',
        [profileId, profileId],
      );
      return AdherenceSummary.fromLocal(
        occurrences: occurrences,
        events: events,
        clock: clock,
        hasPendingChanges: pending.isNotEmpty,
      );
    });
  }

  Future<void> takeOccurrence(String occurrenceId, {DateTime? clock}) async {
    final db = await _db;
    final now = clock ?? DateTime.now();
    await db.transaction((tx) async {
      final rows = await tx.query(
        'dose_occurrences',
        where: 'id = ? AND profile_id = ? AND deleted_at IS NULL',
        whereArgs: [occurrenceId, profileId],
      );
      if (rows.isEmpty) throw StateError('Không tìm thấy cữ thuốc của bạn');
      final dose = rows.single;
      if (dose['status'] == 'taken' || dose['status'] == 'taken_late') return;
      if (dose['status'] != 'scheduled') throw StateError('Cữ thuốc đã đóng');
      final due = DateTime.parse(dose['scheduled_for'] as String).toLocal();
      if (now.isBefore(due.subtract(const Duration(minutes: 30)))) {
        throw StateError('Chỉ được xác nhận trong vòng 30 phút trước giờ uống');
      }
      if (!now.isBefore(DateTime(due.year, due.month, due.day, 23, 59))) {
        throw StateError('Không thể xác nhận cữ đã qua ngày');
      }
      final id = dose['schedule_id'] as String;
      await _requireLot(tx, id);
      final rule = (await tx.query(
        'schedule_rules',
        where: 'id = ? AND status = ? AND deleted_at IS NULL',
        whereArgs: [id, 'active'],
      )).single;
      final quantity = (rule['dose_amount'] as num).toDouble();
      final stock = (await tx.query(
        'current_stock',
        where: 'stock_lot_id = ?',
        whereArgs: [id],
      )).single;
      if ((stock['quantity'] as num) < quantity) {
        throw StateError('Không đủ thuốc trong tủ');
      }
      final identity = (await tx.query('app_identity')).single;
      final eventId = _uuid.v4();
      final status = now.isAfter(due.add(const Duration(minutes: 30)))
          ? 'taken_late'
          : 'taken';
      await tx.insert('intake_events', {
        'id': eventId,
        'profile_id': profileId,
        'occurrence_id': occurrenceId,
        'event_type': status,
        'actual_at': now.toUtc().toIso8601String(),
        'recorded_by_user_id': userId,
        'device_id': identity['device_id'],
        'mutation_id': _uuid.v4(),
        'created_at': _now,
        'stock_lot_id': id,
        'dose_quantity': quantity,
      });
      await _movement(
        tx,
        id,
        -quantity,
        'consume',
        reason: 'Đã uống thuốc',
        intakeId: eventId,
      );
      await tx.update(
        'dose_occurrences',
        {'status': status},
        where: 'id = ?',
        whereArgs: [occurrenceId],
      );
    });
  }

  Future<void> configureRecurrence(
    String medicineId, {
    required int frequencyType,
    required Set<int> weekdays,
  }) async {
    final db = await _db;
    await db.transaction((tx) async {
      await _requireLot(tx, medicineId);
      await tx.update(
        'schedule_rules',
        {
          'recurrence_type': frequencyType == 1
              ? 'interval_days'
              : frequencyType == 2
              ? 'weekdays'
              : 'daily',
          'interval_days': frequencyType == 1 ? 2 : null,
          'weekdays_json': frequencyType == 2
              ? jsonEncode(weekdays.toList()..sort())
              : null,
        },
        where: 'id = ? AND profile_id = ?',
        whereArgs: [medicineId, profileId],
      );
    });
  }
}
