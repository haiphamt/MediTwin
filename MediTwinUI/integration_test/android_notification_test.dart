import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:meditwin/core/notifications/notification_service.dart';
import 'package:meditwin/core/notifications/firebase_session_service.dart';
import 'package:meditwin/core/notifications/mobile_sync_service.dart';
import 'package:meditwin/features/medicine/data/repositories/local_medicine_repository.dart';
import 'package:meditwin/features/medicine/domain/models/medicine_model.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Android native alarms, persistence and cancellation', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: Text('MediTwin — Android notification QA')),
        ),
      ),
    );
    final service = NotificationService.instance;
    await service.initialize();
    debugPrint('QA_PERMISSIONS_READY');
    await tester.runAsync(() async {
      for (var attempt = 0; attempt < 30; attempt++) {
        if (await service.notificationsAllowed() &&
            await service.exactAlarmsAllowed()) {
          return;
        }
        await Future<void>.delayed(const Duration(seconds: 1));
      }
    });
    // The test runner grants POST_NOTIFICATIONS and exact alarms to this APK.
    expect(await service.notificationsAllowed(), isTrue);
    expect(await service.exactAlarmsAllowed(), isTrue);
    final repository = LocalMedicineRepository(
      userId: const Uuid().v5(Uuid.NAMESPACE_URL, 'meditwin:qa:local'),
      displayName: 'QA patient',
    );
    final medicineId = const Uuid().v4();
    await repository.addMedicine(
      MedicineModel(
        id: medicineId,
        name: 'QA medicine',
        type: MedicineType.otc,
        quantity: 10,
        dosage: '1',
        unit: 'viên',
        reminderTimes: const ['08:00', '20:00'],
      ),
    );
    await service.reconcile(repository);
    final before = await service.plugin.pendingNotificationRequests();
    expect(
      before.where((n) => n.payload?.contains(repository.profileId) ?? false),
      isNotEmpty,
    );
    await repository.deleteMedicine(medicineId);
    await service.reconcile(repository);
    final after = await service.plugin.pendingNotificationRequests();
    expect(
      after.where((n) => n.payload?.contains(repository.profileId) ?? false),
      isEmpty,
    );
    expect(
      (await repository.getMedicines()).where((m) => m.id == medicineId),
      isEmpty,
    );
    await service.sendLocalTest();
    debugPrint('QA_LOCAL_HOME_PENDING');
    // Press Android Home externally during this wait, then capture the OS banner.
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(seconds: 25));
      final active = await service.plugin.getActiveNotifications();
      expect(
        active.any(
          (n) => n.id == NotificationService.notificationId('local-test'),
        ),
        isTrue,
      );
    });
  });

  const qaServer = String.fromEnvironment('MEDITWIN_QA_SERVER');
  testWidgets('Real FCM transport in foreground and Android background', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: Text('MediTwin — real FCM QA'))),
      ),
    );
    final service = NotificationService.instance;
    await service.initialize();
    expect(service.firebaseReady, isTrue);
    await tester.runAsync(() async {
      const customToken = String.fromEnvironment('MEDITWIN_QA_AUTH_TOKEN');
      expect(customToken, isNotEmpty);
      debugPrint('QA_FCM_AUTH_READY');
      await Future<void>.delayed(const Duration(seconds: 4));
      for (var attempt = 0; ; attempt++) {
        try {
          await FirebaseAuth.instance.signInWithCustomToken(customToken);
          break;
        } on FirebaseAuthException catch (e) {
          if (e.code != 'network-request-failed' || attempt >= 2) rethrow;
          await Future<void>.delayed(const Duration(seconds: 3));
        }
      }
      final account = await FirebaseSessionService.refresh();
      await service.registerToken();
      final repository = LocalMedicineRepository(
        userId: account.id,
        displayName: account.fullName,
        serverProfileId: account.profileId,
      );
      final medicineId = const Uuid().v4();
      await repository.addMedicine(
        MedicineModel(
          id: medicineId,
          name: 'QA FCM medicine',
          type: MedicineType.otc,
          quantity: 10,
          dosage: '1',
          unit: 'viên',
          reminderTimes: const ['08:00', '20:00'],
        ),
      );
      await service.reconcile(repository);
      await MobileSyncService.flush();
      expect(MobileSyncService.lastError, isNull);
      final synced = await http.get(Uri.parse('$qaServer/qa/status'));
      expect(
        (jsonDecode(synced.body) as Map<String, dynamic>)['medicines'],
        greaterThan(0),
      );
      await repository.deleteMedicine(medicineId);
      await service.reconcile(repository);
      await MobileSyncService.flush();
      expect(MobileSyncService.lastError, isNull);
      debugPrint('QA_FCM_FOREGROUND_READY');
      await Future<void>.delayed(const Duration(seconds: 4));
      await http.post(Uri.parse('$qaServer/qa/push/foreground'));
      await Future<void>.delayed(const Duration(seconds: 8));
      var active = await service.plugin.getActiveNotifications();
      expect(
        active.any((n) => n.title?.contains('FCM — foreground') ?? false),
        isTrue,
      );
      await service.plugin.cancelAll();
      await http.post(Uri.parse('$qaServer/qa/push/background'));
      debugPrint('QA_FCM_BACKGROUND_PENDING');
      await Future<void>.delayed(const Duration(seconds: 25));
      active = await service.plugin.getActiveNotifications();
      expect(
        active.any((n) => n.title?.contains('FCM — background') ?? false),
        isTrue,
      );
    });
  }, skip: qaServer.isEmpty);

  testWidgets('Recipient isolation and logout suppress stale messages', (
    tester,
  ) async {
    final service = NotificationService.instance;
    await tester.runAsync(() async {
      final account = FirebaseSessionService.current!;
      await service.plugin.cancelAll();
      await service.showRemote(
        const RemoteMessage(
          data: {
            'recipientUserId': 'another-account',
            'title': 'QA must not be displayed',
          },
        ),
      );
      expect(await service.plugin.getActiveNotifications(), isEmpty);
      await service.logout();
      await service.showRemote(
        RemoteMessage(
          data: {
            'recipientUserId': account.id,
            'title': 'QA stale message after logout',
          },
        ),
      );
      expect(await service.plugin.getActiveNotifications(), isEmpty);
      expect(FirebaseAuth.instance.currentUser, isNull);
    });
  }, skip: qaServer.isEmpty);
}
