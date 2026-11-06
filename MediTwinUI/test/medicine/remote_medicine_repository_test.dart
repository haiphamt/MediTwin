import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:meditwin/features/medicine/data/repositories/remote_medicine_repository.dart';
import 'package:meditwin/features/medicine/domain/models/medicine_model.dart';
import 'package:meditwin/core/auth/auth_session.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    authSession.accessToken =
        'test-token.eyJzdWIiOiJ1c2VyLTEyMyIsInNpZCI6ImRldmljZS0xMjMiLCJpYXQiOjEsImV4cCI6OTk5OTk5OTk5OSwiaXNzIjoibWVkaXR3aW4iLCJ0eXBlIjoiYWNjZXNzIn0.sig';
  });

  tearDown(() {
    authSession.clear();
  });

  test(
    'RemoteMedicineRepository fetches and parses medicines from sync pull',
    () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/api/v1/sync/pull');
        expect(
          request.headers['Authorization'],
          'Bearer ${authSession.accessToken}',
        );

        return http.Response(
          jsonEncode({
            'success': true,
            'data': [
              {
                'serverSeq': 1,
                'entityType': 'inventory.stock_lots',
                'entityId': 'lot-1',
                'payload': {
                  'id': 'lot-1',
                  'drug_name_snapshot': 'Paracetamol 500mg',
                  'unit': 'viên',
                  'source_type': 'self_purchased',
                  'deleted_at': null,
                },
              },
              {
                'serverSeq': 2,
                'entityType': 'inventory.stock_movements',
                'entityId': 'mov-1',
                'payload': {
                  'stock_lot_id': 'lot-1',
                  'quantity_delta': 20,
                  'movement_type': 'receive',
                  'created_at': '2026-10-20T10:00:00Z',
                },
              },
              {
                'serverSeq': 3,
                'entityType': 'medication.schedule_rules',
                'entityId': 'lot-1',
                'payload': {
                  'dose_amount': 2,
                  'meal_relation': 'after',
                  'start_date': '2026-10-20',
                  'deleted_at': null,
                },
              },
              {
                'serverSeq': 4,
                'entityType': 'medication.schedule_times',
                'entityId': 'time-1',
                'payload': {
                  'schedule_id': 'lot-1',
                  'local_time': '08:00',
                  'deleted_at': null,
                },
              },
            ],
            'meta': {'cursor': 4, 'hasMore': false},
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = RemoteMedicineRepository(
        userId: 'user-123',
        displayName: 'Patient Test',
        serverProfileId: 'profile-123',
        client: client,
      );

      final medicines = await repo.getMedicines();
      expect(medicines.length, 1);
      expect(medicines.first.id, 'lot-1');
      expect(medicines.first.name, 'Paracetamol 500mg');
      expect(medicines.first.quantity, 20);
      expect(medicines.first.mealTiming, MealTiming.after);
      expect(medicines.first.reminderTimes, ['08:00']);
    },
  );

  test(
    'RemoteMedicineRepository sends batch mutations when adding medicine',
    () async {
      Map<String, dynamic>? batchBody;

      final client = MockClient((request) async {
        if (request.url.path == '/api/v1/sync/batch') {
          batchBody = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode({
              'success': true,
              'data': [
                {
                  'mutationId': 'mut-1',
                  'status': 'applied',
                  'resultVersion': 1,
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not found', 404);
      });

      final repo = RemoteMedicineRepository(
        userId: 'user-123',
        displayName: 'Patient Test',
        serverProfileId: 'profile-123',
        client: client,
      );

      final med = MedicineModel(
        id: 'lot-new-1',
        name: 'Amoxicillin 500mg',
        type: MedicineType.otc,
        quantity: 10,
        unit: 'viên',
        dosage: '1',
        reminderTimes: ['09:00', '21:00'],
        mealTiming: MealTiming.before,
      );

      await repo.addMedicine(med);

      expect(batchBody, isNotNull);
      expect(batchBody!['deviceId'], 'device-123');
      final mutations = batchBody!['mutations'] as List;
      expect(
        mutations.any((m) => m['entityType'] == 'inventory.stock_lots'),
        isTrue,
      );
      expect(
        mutations.any((m) => m['entityType'] == 'inventory.stock_movements'),
        isTrue,
      );
      expect(
        mutations.any((m) => m['entityType'] == 'medication.schedule_rules'),
        isTrue,
      );
    },
  );

  test(
    'RemoteMedicineRepository updates quantity via stock movement mutation',
    () async {
      Map<String, dynamic>? batchBody;

      final client = MockClient((request) async {
        if (request.url.path == '/api/v1/sync/batch') {
          batchBody = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode({
              'success': true,
              'data': [
                {
                  'mutationId': 'm-adj',
                  'status': 'applied',
                  'resultVersion': 1,
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not found', 404);
      });

      final repo = RemoteMedicineRepository(
        userId: 'user-123',
        displayName: 'Patient Test',
        serverProfileId: 'profile-123',
        client: client,
      );

      await repo.updateQuantity('lot-new-1', 5);

      expect(batchBody, isNotNull);
      final mutations = batchBody!['mutations'] as List;
      final movement = mutations.firstWhere(
        (m) => m['entityType'] == 'inventory.stock_movements',
      );
      expect(movement['patch']['quantity_delta'], 5);
      expect(movement['patch']['movement_type'], 'receive');
    },
  );

  test('RemoteMedicineRepository keeps an empty account empty', () async {
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'success': true,
          'data': [],
          'meta': {'cursor': 0, 'hasMore': false},
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final repo = RemoteMedicineRepository(
      userId: 'user-123',
      displayName: 'Patient Test',
      serverProfileId: 'profile-123',
      client: client,
    );

    final medicines = await repo.getMedicines();
    expect(medicines, isEmpty);

    final prescriptions = await repo.getPrescriptions();
    expect(prescriptions, isEmpty);

    final reminders = await repo.todayReminders();
    expect(reminders, isEmpty);
  });
}
