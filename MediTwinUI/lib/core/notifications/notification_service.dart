import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:uuid/uuid.dart';

import '../../features/medicine/data/repositories/local_medicine_repository.dart';
import '../database/local_database.dart';
import 'firebase_session_service.dart';
import 'mobile_sync_service.dart';

@pragma('vm:entry-point')
Future<void> notificationActionBackground(NotificationResponse response) async {
  await NotificationService.instance.initialize();
  await NotificationService.instance.handleResponse(response);
}

@pragma('vm:entry-point')
Future<void> firebaseMessageBackground(RemoteMessage message) async {
  await Firebase.initializeApp();
  // Notification + data messages are displayed by Android while backgrounded.
  // Do not display them a second time from this isolate.
  if (message.notification == null) {
    await NotificationService.instance.initialize(initializeFirebase: false);
    await NotificationService.instance.showRemote(message);
  }
}

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();
  final plugin = FlutterLocalNotificationsPlugin();
  final changes = StreamController<void>.broadcast();
  bool _initialized = false;
  bool firebaseReady = false;
  bool pushRegistered = false;
  String? firebaseError;
  String? schedulingError;
  void Function()? onOpen;
  Future<void> _queue = Future.value();
  static const channelId = 'meditwin_reminders';
  static String get apiUrl => FirebaseSessionService.apiUrl;

  Future<void> initialize({bool initializeFirebase = true}) async {
    if (kIsWeb || !Platform.isAndroid) return;
    if (!_initialized) {
      tz_data.initializeTimeZones();
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('device-timezone', zone.identifier);
      await plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
        ),
        onDidReceiveNotificationResponse: (r) async {
          await handleResponse(r);
        },
        onDidReceiveBackgroundNotificationResponse:
            notificationActionBackground,
      );
      await plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              channelId,
              'Nhắc thuốc và cảnh báo người thân',
              description: 'Thông báo lịch uống thuốc và cảnh báo bỏ lỡ cữ',
              importance: Importance.max,
            ),
          );
      _initialized = true;
      final launch = await plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        final response = launch?.notificationResponse;
        if (response != null) await handleResponse(response);
      }
    }
    if (initializeFirebase && !firebaseReady) {
      try {
        await Firebase.initializeApp().timeout(const Duration(seconds: 10));
        FirebaseMessaging.onBackgroundMessage(firebaseMessageBackground);
        FirebaseMessaging.onMessage.listen((m) async {
          await showRemote(m);
        });
        FirebaseMessaging.onMessageOpenedApp.listen((_) => onOpen?.call());
        FirebaseMessaging.instance.onTokenRefresh.listen((_) async {
          await _retryRegistration();
        });
        firebaseReady = true;
        firebaseError = null;
        await FirebaseSessionService.restore();
        await registerToken();
        final initial = await FirebaseMessaging.instance
            .getInitialMessage()
            .timeout(const Duration(seconds: 5));
        if (initial != null) onOpen?.call();
      } catch (e) {
        firebaseError = 'Chưa cấu hình hoặc chưa kết nối Firebase';
        debugPrint('FCM unavailable: ${e.runtimeType}');
      }
    }
  }

  Future<bool> requestPermissions() async {
    await initialize();
    final android = plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return false;
    final allowed = await android.requestNotificationsPermission() ?? false;
    if (!allowed) return false;
    final exact = await android.canScheduleExactNotifications() ?? false;
    if (!exact) await android.requestExactAlarmsPermission();
    return await android.canScheduleExactNotifications() ?? false;
  }

  Future<bool> notificationsAllowed() async =>
      await plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.areNotificationsEnabled() ??
      false;

  Future<bool> exactAlarmsAllowed() async =>
      await plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.canScheduleExactNotifications() ??
      false;

  static int notificationId(String key) {
    var hash = 0x811c9dc5;
    for (final byte in utf8.encode(key)) {
      hash = ((hash ^ byte) * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }

  static List<DateTime> reminderInstants(DateTime due) =>
      List.generate(4, (i) => due.add(Duration(minutes: i * 20)))
          .where(
            (d) => d.isBefore(DateTime(due.year, due.month, due.day, 23, 59)),
          )
          .toList();

  Future<void> reconcile(LocalMedicineRepository repository) {
    final task = _queue.catchError((_) {}).then((_) => _reconcile(repository));
    _queue = task;
    return task;
  }

  Future<void> _reconcile(LocalMedicineRepository repository) async {
    await initialize();
    if (!_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('notification-user', repository.userId);
    await prefs.setString('notification-user-name', repository.displayName);
    await prefs.setString('notification-profile', repository.profileId);
    final pending = await plugin.pendingNotificationRequests();
    // Cancel only our local dose alarms, leaving unrelated remote notifications.
    for (final item in pending) {
      final data = _decode(item.payload);
      if (data?['occurrenceId'] != null) await plugin.cancel(item.id);
    }
    final doses = await repository.pendingDoses();
    if (firebaseReady) {
      unawaited(_retryRegistration().then((_) => MobileSyncService.flush()));
    }
    if (doses.isEmpty) {
      schedulingError = null;
      return;
    }
    if (!await notificationsAllowed() || !await exactAlarmsAllowed()) {
      schedulingError =
          'Cần bật quyền thông báo và Báo thức & lời nhắc trong cài đặt Android';
      return;
    }
    for (final dose in doses) {
      final due = DateTime.parse(dose['scheduled_for'] as String).toLocal();
      final times = reminderInstants(due);
      for (var attempt = 0; attempt < times.length; attempt++) {
        final time = times[attempt];
        if (!time.isAfter(DateTime.now())) continue;
        final id = dose['id'] as String;
        final payload = jsonEncode({
          'occurrenceId': id,
          'userId': repository.userId,
          'profileId': repository.profileId,
        });
        final meal = switch (dose['meal_relation']) {
          'before' => 'trước ăn',
          'after' => 'sau ăn',
          'during' => 'trong bữa ăn',
          _ => '',
        };
        await plugin.zonedSchedule(
          notificationId('$id:$attempt'),
          attempt == 0
              ? 'Đến giờ uống ${dose['drug_name_snapshot']}'
              : 'Nhắc lại uống thuốc (lần $attempt)',
          '${dose['drug_name_snapshot']}: ${dose['dose_amount']} ${dose['dose_unit']} $meal',
          tz.TZDateTime.from(time, tz.local),
          const NotificationDetails(
            android: AndroidNotificationDetails(
              channelId,
              'Nhắc thuốc và cảnh báo người thân',
              importance: Importance.max,
              priority: Priority.max,
              category: AndroidNotificationCategory.alarm,
              fullScreenIntent: true,
              audioAttributesUsage: AudioAttributesUsage.alarm,
              visibility: NotificationVisibility.private,
              actions: [
                AndroidNotificationAction(
                  'taken',
                  'ĐÃ UỐNG',
                  showsUserInterface: true,
                  cancelNotification: false,
                ),
              ],
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          payload: payload,
        );
      }
    }
    schedulingError = null;
  }

  Map<String, dynamic>? _decode(String? payload) {
    try {
      return payload == null
          ? null
          : jsonDecode(payload) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> handleResponse(NotificationResponse response) async {
    final data = _decode(response.payload);
    if (data == null) return;
    if (response.actionId == 'taken' && data['occurrenceId'] != null) {
      final prefs = await SharedPreferences.getInstance();
      final current = prefs.getString('notification-user');
      if (current != data['userId']) {
        return; // Reject stale actions after account switch.
      }
      final repository = LocalMedicineRepository(
        userId: current!,
        displayName: prefs.getString('notification-user-name') ?? '',
        serverProfileId: prefs.getString('notification-profile'),
      );
      try {
        await repository.takeOccurrence(data['occurrenceId'] as String);
        await cancelOccurrence(data['occurrenceId'] as String);
        unawaited(MobileSyncService.flush());
        changes.add(null);
      } catch (e) {
        await plugin.show(
          notificationId('intake-error'),
          'Chưa thể xác nhận đã uống',
          '$e',
          const NotificationDetails(
            android: AndroidNotificationDetails(
              channelId,
              'Nhắc thuốc và cảnh báo người thân',
              importance: Importance.max,
              priority: Priority.high,
            ),
          ),
        );
      }
    }
    onOpen?.call();
  }

  Future<void> cancelOccurrence(String id) async {
    for (var attempt = 0; attempt < 4; attempt++) {
      await plugin.cancel(notificationId('$id:$attempt'));
    }
  }

  Future<void> showRemote(RemoteMessage message) async {
    final prefs = await SharedPreferences.getInstance();
    // The FCM isolate can outlive a login/logout in the main isolate.
    await prefs.reload();
    final current = prefs.getString('notification-server-user');
    if (current == null || message.data['recipientUserId'] != current) return;
    await plugin.show(
      notificationId(
        message.data['notificationId'] ??
            message.messageId ??
            const Uuid().v4(),
      ),
      message.notification?.title ?? message.data['title'] ?? 'MediTwin',
      message.notification?.body ??
          message.data['body'] ??
          'Bạn có thông báo mới',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          'Nhắc thuốc và cảnh báo người thân',
          importance: Importance.max,
          priority: Priority.max,
          visibility: NotificationVisibility.private,
        ),
      ),
      payload: jsonEncode(message.data),
    );
    changes.add(null);
  }

  Future<void> registerToken() async {
    if (!firebaseReady) return;
    final access = await FirebaseSessionService.accessToken();
    if (access == null) return;
    final account = FirebaseSessionService.current;
    if (account == null) return;
    final prefs = await SharedPreferences.getInstance();
    final database = await LocalDatabase.instance.database;
    final identity = await database.query('app_identity');
    var deviceId = prefs.getString('push-device-id:${account.id}');
    if (deviceId == null &&
        identity.isNotEmpty &&
        identity.single['user_id'] == account.id) {
      deviceId = identity.single['device_id'] as String;
    }
    deviceId ??= const Uuid().v4();
    await prefs.setString('push-device-id', deviceId);
    await prefs.setString('push-device-id:${account.id}', deviceId);
    if (identity.isNotEmpty) {
      await database.update('app_identity', {
        'user_id': account.id,
        'device_id': deviceId,
      }, where: 'singleton_id = 1');
    }
    final token = await FirebaseMessaging.instance.getToken().timeout(
      const Duration(seconds: 10),
    );
    if (token == null) return;
    final result = await http
        .post(
          Uri.parse('$apiUrl/devices/push-token'),
          headers: {
            'Authorization': 'Bearer $access',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'deviceId': deviceId,
            'token': token,
            'platform': 'android',
          }),
        )
        .timeout(const Duration(seconds: 15));
    if (result.statusCode != 200) {
      throw StateError(
        'Không đăng ký được thiết bị nhận push (${result.statusCode})',
      );
    }
    final json = jsonDecode(result.body) as Map<String, dynamic>;
    await prefs.setString(
      'notification-server-user',
      json['data']['userId'] as String,
    );
    pushRegistered = true;
  }

  Future<void> _retryRegistration() async {
    try {
      await registerToken();
      firebaseError = null;
    } catch (_) {
      pushRegistered = false;
      firebaseError =
          'Chưa đăng ký được thiết bị với backend; sẽ thử lại khi có mạng';
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    // Suppress queued messages immediately, including while offline revocation waits.
    await prefs.remove('notification-server-user');
    final deviceId = prefs.getString('push-device-id');
    if (firebaseReady) {
      final access = await FirebaseSessionService.accessToken();
      if (access != null && deviceId != null) {
        try {
          await http
              .delete(
                Uri.parse('$apiUrl/devices/$deviceId/push-token'),
                headers: {'Authorization': 'Bearer $access'},
              )
              .timeout(const Duration(seconds: 5));
        } catch (_) {
          /* Recipient guard below still suppresses old-account messages offline. */
        }
      }
      await prefs.remove('notification-server-user');
      try {
        await FirebaseMessaging.instance.deleteToken().timeout(
          const Duration(seconds: 5),
        );
      } catch (_) {
        /* SDK token rotation is retried on the next registration. */
      }
      await FirebaseAuth.instance.signOut();
    }
    if (_initialized) await plugin.cancelAll();
    await prefs.remove('notification-user');
    await prefs.remove('notification-server-user');
    await FirebaseSessionService.clear();
    pushRegistered = false;
  }

  Future<void> sendLocalTest() async {
    if (!await requestPermissions()) {
      throw StateError('Chưa cấp quyền thông báo/báo thức');
    }
    await plugin.zonedSchedule(
      notificationId('local-test'),
      'MediTwin — kiểm tra thông báo',
      'Thông báo này được hệ điều hành Android phát ngoài màn hình chính.',
      tz.TZDateTime.now(tz.local).add(const Duration(seconds: 15)),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          'Nhắc thuốc và cảnh báo người thân',
          importance: Importance.max,
          priority: Priority.max,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }
}
