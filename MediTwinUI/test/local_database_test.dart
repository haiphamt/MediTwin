import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:meditwin/core/database/local_database.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    // Khởi tạo sqflite_common_ffi cho môi trường desktop/test runner
    sqfliteFfiInit();
    LocalDatabase.instance.setDatabaseFactory(databaseFactoryFfi);
  });

  tearDown(() async {
    await LocalDatabase.instance.close();
  });

  test('LocalDatabase executes migrations and creates core schema tables', () async {
    final db = await LocalDatabase.instance.initDatabase(inMemory: true);
    expect(db.isOpen, isTrue);

    // Lấy danh sách toàn bộ bảng từ sqlite_master
    final tablesResult = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name;",
    );
    final tableNames = tablesResult.map((r) => r['name'] as String).toSet();

    // Kiểm tra các bảng cốt lõi theo hợp đồng Local-First
    expect(tableNames.contains('schedule_rules'), isTrue,
        reason: 'Bảng schedule_rules phải tồn tại');
    expect(tableNames.contains('schedule_times'), isTrue,
        reason: 'Bảng schedule_times phải tồn tại');
    expect(tableNames.contains('dose_occurrences'), isTrue,
        reason: 'Bảng dose_occurrences phải tồn tại');
    expect(tableNames.contains('intake_events'), isTrue,
        reason: 'Bảng intake_events phải tồn tại');
    expect(tableNames.contains('mutation_queue'), isTrue,
        reason: 'Bảng mutation_queue phải tồn tại');
    expect(tableNames.contains('sync_cursor'), isTrue,
        reason: 'Bảng sync_cursor phải tồn tại');
    expect(tableNames.contains('profiles'), isTrue,
        reason: 'Bảng profiles phải tồn tại');
    expect(tableNames.contains('stock_lots'), isTrue,
        reason: 'Bảng stock_lots phải tồn tại');
    expect(tableNames.contains('stock_movements'), isTrue,
        reason: 'Bảng stock_movements phải tồn tại');
  });

  test('LocalDatabase inserts and queries schedule_rules and dose_occurrences', () async {
    final db = await LocalDatabase.instance.initDatabase(inMemory: true);

    // 0. Cài đặt app_identity
    await db.insert('app_identity', {
      'singleton_id': 1,
      'user_id': 'user-1',
      'device_id': 'device-test-1',
      'updated_at': DateTime.now().toIso8601String(),
    });

    // 1. Tạo profile hợp lệ
    final profileId = 'prof-test-123';
    await db.insert('profiles', {
      'id': profileId,
      'owner_user_id': 'user-1',
      'profile_type': 'self',
      'display_name': 'Nguyen Van A',
      'updated_at': DateTime.now().toIso8601String(),
    });

    // 2. Tạo schedule_rules
    final ruleId = 'rule-paracetamol-001';
    await db.insert('schedule_rules', {
      'id': ruleId,
      'profile_id': profileId,
      'drug_name_snapshot': 'Paracetamol 500mg',
      'dose_amount': 1.0,
      'dose_unit': 'viên',
      'recurrence_type': 'daily',
      'meal_relation': 'after',
      'start_date': '2026-09-22',
      'timezone': 'Asia/Ho_Chi_Minh',
      'status': 'active',
      'updated_at': DateTime.now().toIso8601String(),
    });

    // 3. Tạo dose_occurrences
    final occId = 'occ-uuidv5-001';
    await db.insert('dose_occurrences', {
      'id': occId,
      'profile_id': profileId,
      'schedule_id': ruleId,
      'scheduled_for': '2026-09-22T08:00:00+07:00',
      'status': 'scheduled',
      'snooze_count': 0,
      'updated_at': DateTime.now().toIso8601String(),
    });

    // Kiểm tra truy vấn
    final rules = await db.query(
      'schedule_rules',
      where: 'id = ?',
      whereArgs: [ruleId],
    );
    expect(rules.length, equals(1));
    expect(rules.first['drug_name_snapshot'], equals('Paracetamol 500mg'));

    final occs = await db.query(
      'dose_occurrences',
      where: 'id = ?',
      whereArgs: [occId],
    );
    expect(occs.length, equals(1));
    expect(occs.first['status'], equals('scheduled'));
  });

  test('LocalDatabase triggers generate mutation_queue entries on insert', () async {
    final db = await LocalDatabase.instance.initDatabase(inMemory: true);

    // Cài đặt app_identity để trigger outbox hoạt động
    await db.insert('app_identity', {
      'singleton_id': 1,
      'user_id': 'test-user-uuid',
      'device_id': 'test-device-uuid',
      'updated_at': DateTime.now().toIso8601String(),
    });

    // Chèn profile mới
    final profileId = 'prof-outbox-test';
    await db.insert('profiles', {
      'id': profileId,
      'owner_user_id': 'test-user-uuid',
      'profile_type': 'self',
      'display_name': 'Tran Thi B',
      'updated_at': DateTime.now().toIso8601String(),
    });

    // Kiểm tra trigger trg_profiles_insert_outbox đã tự động sinh bản ghi trong mutation_queue
    final mutations = await db.query(
      'mutation_queue',
      where: "entity_type = 'health.profiles' AND entity_id = ?",
      whereArgs: [profileId],
    );
    expect(mutations.isNotEmpty, isTrue,
        reason: 'Trigger outbox phải tự động sinh mutation vào mutation_queue');
    expect(mutations.first['operation'], equals('insert'));
  });
}
