import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:meditwin/core/database/local_database.dart';
import 'package:meditwin/core/notifications/notification_service.dart';
import 'package:meditwin/features/medicine/data/repositories/local_medicine_repository.dart';
import 'package:meditwin/features/medicine/domain/models/medicine_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final storage = LocalDatabase.instance;
  late LocalMedicineRepository repository;
  setUp(() async {
    sqfliteFfiInit();
    SharedPreferences.setMockInitialValues({});
    await storage.initDatabase(inMemory: true, factory: databaseFactoryFfi);
    repository = LocalMedicineRepository(
      userId: 'qa-user',
      displayName: 'QA user',
    );
  });
  tearDown(() async => storage.close());
  MedicineModel medicine({String id = 'qa-medicine', int quantity = 10}) =>
      MedicineModel(
        id: id,
        name: 'QA Paracetamol',
        type: MedicineType.otc,
        quantity: quantity,
        dosage: '2',
        unit: 'viên',
        reminderTimes: const ['08:00', '20:00'],
      );

  test(
    'add persists stock, schedule and sync mutations; delete cancels future doses and retains audit',
    () async {
      await repository.addMedicine(medicine());
      expect((await repository.getMedicines()).single.quantity, 10);
      final db = await storage.database;
      expect(
        (await db.query('mutation_queue')).map((m) => m['entity_type']),
        contains('inventory.stock_lots'),
      );
      await repository.expandOccurrences();
      expect(await db.query('dose_occurrences'), hasLength(14));
      await repository.deleteMedicine('qa-medicine');
      expect(await repository.getMedicines(), isEmpty);
      expect(await repository.pendingDoses(), isEmpty);
      expect(await db.query('stock_movements'), hasLength(1));
      expect((await db.query('stock_lots')).single['deleted_at'], isNotNull);
      expect(
        await db.query(
          'mutation_queue',
          where:
              "entity_type = 'inventory.stock_lots' AND operation = 'delete'",
        ),
        hasLength(1),
      );
    },
  );

  test('inventory survives closing and reopening the actual file', () async {
    final folder = await Directory.systemTemp.createTemp('meditwin-qa-');
    final path = '${folder.path}/cabinet.db';
    await storage.initDatabase(customPath: path, factory: databaseFactoryFfi);
    await repository.addMedicine(medicine());
    await storage.close();
    await storage.initDatabase(customPath: path, factory: databaseFactoryFfi);
    final reopened = LocalMedicineRepository(
      userId: 'qa-user',
      displayName: 'QA user',
    );
    expect((await reopened.getMedicines()).single.quantity, 10);
    await storage.close();
    expect(
      folder.absolute.path.startsWith(Directory.systemTemp.absolute.path),
      isTrue,
    );
    await folder.delete(recursive: true);
  });

  test(
    'editing a schedule keeps valid dose IDs and uses its stored zone',
    () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('device-timezone', 'Asia/Tokyo');
      final tomorrow = DateTime.now().toUtc().add(
        const Duration(hours: 9, days: 1),
      );
      final day = DateTime.utc(tomorrow.year, tomorrow.month, tomorrow.day);
      final original = medicine().copyWith(startDate: day);
      await repository.addMedicine(original);
      await repository.expandOccurrences();
      final db = await storage.database;
      final morningBefore = (await db.query(
        'dose_occurrences',
        orderBy: 'scheduled_for',
      )).first;
      final morning = day.subtract(const Duration(hours: 1));
      expect(DateTime.parse(morningBefore['scheduled_for'] as String), morning);

      await prefs.setString('device-timezone', 'UTC');
      await repository.updateMedicine(
        original.copyWith(reminderTimes: ['08:00', '21:00']),
      );
      final rows = await db.query('dose_occurrences', orderBy: 'scheduled_for');
      expect(rows.first['id'], morningBefore['id']);
      expect(rows.take(3).map((row) => row['status']), [
        'scheduled',
        'cancelled',
        'scheduled',
      ]);
      expect(
        DateTime.parse(rows[2]['scheduled_for'] as String),
        day.add(const Duration(hours: 12)),
      );
      expect(
        (await db.query('schedule_rules')).single['timezone'],
        'Asia/Tokyo',
      );
    },
  );

  test(
    'another account cannot see, delete or change the owner inventory',
    () async {
      await repository.addMedicine(medicine());
      final other = LocalMedicineRepository(
        userId: 'other-user',
        displayName: 'Other',
      );
      expect(await other.getMedicines(), isEmpty);
      await expectLater(other.deleteMedicine('qa-medicine'), throwsStateError);
      await expectLater(
        other.updateQuantity('qa-medicine', 1),
        throwsStateError,
      );
      expect((await repository.getMedicines()).single.quantity, 10);
    },
  );

  test(
    'negative stock is rejected atomically without false stock movement',
    () async {
      await repository.addMedicine(medicine(quantity: 1));
      await expectLater(
        repository.updateQuantity('qa-medicine', -2),
        throwsStateError,
      );
      expect((await repository.getMedicines()).single.quantity, 1);
      expect(
        await (await storage.database).query('stock_movements'),
        hasLength(1),
      );
    },
  );

  test(
    'taken action consumes the prescribed dose once and stops pending reminders',
    () async {
      await repository.addMedicine(medicine());
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day, 12);
      await repository.expandOccurrences(clock: today);
      final db = await storage.database;
      final doses = await db.query(
        'dose_occurrences',
        orderBy: 'scheduled_for',
      );
      final first = doses.first;
      final due = DateTime.parse(first['scheduled_for'] as String).toLocal();
      await repository.takeOccurrence(
        first['id'] as String,
        clock: due.add(const Duration(minutes: 1)),
      );
      await repository.takeOccurrence(
        first['id'] as String,
        clock: due.add(const Duration(minutes: 2)),
      );
      expect((await repository.getMedicines()).single.quantity, 8);
      expect(await db.query('intake_events'), hasLength(1));
      final adherence = await repository.adherenceSummary(
        clock: due.add(const Duration(minutes: 2)),
      );
      expect(adherence.days.fold(0, (sum, day) => sum + day.taken), 1);
      expect(adherence.hasPendingChanges, isTrue);
      final other = LocalMedicineRepository(
        userId: 'other-user',
        displayName: 'Other',
      );
      final otherAdherence = await other.adherenceSummary();
      expect(otherAdherence.currentStreak, 0);
      expect(otherAdherence.days.every((day) => day.taken == 0), isTrue);
      expect(
        (await db.query(
          'mutation_queue',
          where: "entity_type = 'medication.record_intake'",
        )).length,
        1,
      );
    },
  );

  test(
    'retry plan is exactly 0,20,40,60 minutes and does not cross day close',
    () {
      final due = DateTime(2026, 10, 14, 8);
      expect(
        NotificationService.reminderInstants(
          due,
        ).map((d) => d.difference(due).inMinutes),
        [0, 20, 40, 60],
      );
      expect(
        NotificationService.reminderInstants(DateTime(2026, 10, 14, 23, 50)),
        hasLength(1),
      );
      expect(
        NotificationService.notificationId('dose:1'),
        NotificationService.notificationId('dose:1'),
      );
    },
  );
}
