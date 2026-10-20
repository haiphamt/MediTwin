import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'firebase_session_service.dart';
import 'mobile_sync_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'notification_service.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});
  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool _allowed = false, _exact = false, _busy = false;
  String? _message;
  List<Map<String, dynamic>> _profiles = [];
  final service = NotificationService.instance;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    await service.initialize();
    final allowed = await service.notificationsAllowed();
    final exact = await service.exactAlarmsAllowed();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.emailVerified) {
      try {
        final response = await http
            .get(
              Uri.parse(
                '${FirebaseSessionService.apiUrl}/notifications/caregiver-profiles',
              ),
              headers: {'Authorization': 'Bearer ${await user.getIdToken()}'},
            )
            .timeout(const Duration(seconds: 10));
        if (response.statusCode == 200) {
          _profiles =
              ((jsonDecode(response.body) as Map<String, dynamic>)['data']
                      as List)
                  .cast<Map<String, dynamic>>();
        }
      } catch (_) {
        if (mounted) {
          setState(
            () => _message =
                'Chưa tải được tùy chọn người thân; hãy thử lại khi có mạng',
          );
        }
      }
    }
    if (mounted) {
      setState(() {
        _allowed = allowed;
        _exact = exact;
      });
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _message = '$e');
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        await _refresh();
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Thông báo và nhắc thuốc')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ListTile(
          title: const Text('Thông báo trên màn hình chính'),
          subtitle: Text(_allowed ? 'Đã cấp quyền' : 'Chưa cấp quyền'),
        ),
        ListTile(
          title: const Text('Báo thức đúng giờ'),
          subtitle: Text(
            _exact ? 'Đã cấp quyền' : 'Cần bật Báo thức & lời nhắc',
          ),
        ),
        ListTile(
          title: const Text('Kết nối thông báo từ máy chủ'),
          subtitle: Text(
            service.firebaseReady
                ? service.firebaseError ??
                      (service.pushRegistered
                          ? 'Máy chủ đã đăng ký thiết bị nhận push'
                          : 'Firebase sẵn sàng; cần đăng nhập để đăng ký thiết bị')
                : service.firebaseError ?? 'Chưa cấu hình Firebase',
          ),
        ),
        if (service.schedulingError != null)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              service.schedulingError!,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        FilledButton(
          onPressed: _busy
              ? null
              : () => _run(() async {
                  if (!await service.requestPermissions()) {
                    throw StateError('Chưa cấp đủ quyền');
                  }
                  if (mounted) {
                    setState(
                      () => _message =
                          'Đã cấp quyền. Quay lại trang chủ để cập nhật lịch nhắc.',
                    );
                  }
                }),
          child: const Text('Bật quyền thông báo và báo thức'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: _busy
              ? null
              : () => _run(() async {
                  await service.plugin
                      .resolvePlatformSpecificImplementation<
                        AndroidFlutterLocalNotificationsPlugin
                      >()
                      ?.requestFullScreenIntentPermission();
                }),
          child: const Text('Cho phép báo thức trên màn hình khóa'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: _busy
              ? null
              : () => _run(() async {
                  await service.sendLocalTest();
                  if (mounted) {
                    setState(
                      () => _message =
                          'Đã đặt thông báo thử sau 15 giây. Bấm Home của Android để kiểm tra.',
                    );
                  }
                }),
          child: const Text('Thử thông báo sau 15 giây'),
        ),
        if (_message != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(_message!),
          ),
        OutlinedButton(
          onPressed: _busy
              ? null
              : () => _run(() async {
                  final user = FirebaseAuth.instance.currentUser;
                  if (user == null) throw StateError('Vui lòng đăng nhập');
                  await service.registerToken();
                  final response = await http
                      .post(
                        Uri.parse(
                          '${FirebaseSessionService.apiUrl}/notifications/test',
                        ),
                        headers: {
                          'Authorization': 'Bearer ${await user.getIdToken()}',
                          'Content-Type': 'application/json',
                        },
                        body: jsonEncode({'delaySeconds': 15}),
                      )
                      .timeout(const Duration(seconds: 10));
                  if (response.statusCode != 200) {
                    throw StateError(
                      'Chưa xếp hàng được thông báo thử từ máy chủ',
                    );
                  }
                  if (mounted) {
                    setState(
                      () => _message =
                          'Đã xếp hàng thông báo thử. Bấm Home; worker sẽ gửi qua Firebase sau khoảng 15 giây.',
                    );
                  }
                }),
          child: const Text('Thử thông báo từ máy chủ'),
        ),
        const Text(
          'Lịch nhắc thuốc chạy ngoại tuyến. Cảnh báo người thân dùng mạng qua Firebase; chỉ tài khoản có quyền được máy chủ gửi thông báo.',
        ),
        if (MobileSyncService.lastError != null)
          Text(MobileSyncService.lastError!),
        const SizedBox(height: 16),
        const Text('Nhắc thuốc cho người thân đang chăm sóc'),
        const Text(
          'Mặc định tắt cho từng hồ sơ. Cảnh báo bỏ lỡ liên tiếp vẫn gửi cho người có quyền chăm sóc.',
        ),
        for (final profile in _profiles)
          SwitchListTile(
            title: Text(profile['displayName'] as String),
            value: profile['enabled'] as bool,
            onChanged: _busy
                ? null
                : (enabled) => _run(() async {
                    final user = FirebaseAuth.instance.currentUser;
                    if (user == null) throw StateError('Vui lòng đăng nhập');
                    final response = await http
                        .patch(
                          Uri.parse(
                            '${FirebaseSessionService.apiUrl}/profiles/${profile['profileId']}/notification-settings',
                          ),
                          headers: {
                            'Authorization':
                                'Bearer ${await user.getIdToken()}',
                            'Content-Type': 'application/json',
                          },
                          body: jsonEncode({'enabled': enabled}),
                        )
                        .timeout(const Duration(seconds: 10));
                    if (response.statusCode != 200) {
                      throw StateError(
                        'Chưa lưu được tùy chọn nhận nhắc thuốc',
                      );
                    }
                    profile['enabled'] = enabled;
                  }),
          ),
        TextButton(
          onPressed: () => context.go('/home'),
          child: const Text('Về trang chủ'),
        ),
      ],
    ),
  );
}
