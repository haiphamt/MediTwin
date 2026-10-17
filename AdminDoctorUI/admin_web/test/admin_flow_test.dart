import 'dart:convert';
import 'package:admin_web/core/network/admin_api.dart';
import 'package:admin_web/features/forum_moderation/presentation/screens/forum_moderation_screen.dart';
import 'package:admin_web/features/settings/presentation/screens/admin_settings_topics_screen.dart';
import 'package:admin_web/features/doctor_verification/presentation/screens/verification_list_screen.dart';
import 'package:admin_web/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> session({
  String role = 'admin',
  String token = 'access',
}) => {
  'access_token': token,
  'refresh_token': 'refresh-$token',
  'user': {
    'id': 'admin-id',
    'role': role,
    'display_name': 'Quản trị viên',
    'email': 'admin@example.test',
  },
};
http.Response ok(dynamic data) => http.Response(
  jsonEncode({'success': true, 'data': data}),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  test('unauthenticated calls never send an admin request', () async {
    var sent = 0;
    final api = AdminApi(
      client: MockClient((_) async {
        sent++;
        return ok([]);
      }),
    );
    await expectLater(
      api.get('/admin/forum/reports'),
      throwsA(isA<AdminApiException>()),
    );
    expect(sent, 0);
  });

  test('non-admin login is revoked and cannot enter the portal', () async {
    var revoked = false;
    final api = AdminApi(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/login')) {
          return ok(session(role: 'patient'));
        }
        expect(request.url.path, '/api/v1/auth/logout');
        revoked = true;
        return ok(null);
      }),
    );
    await expectLater(
      api.login('patient@example.test', 'password'),
      throwsA(isA<AdminApiException>()),
    );
    expect(api.isAuthenticated, false);
    expect(revoked, true);
  });

  test(
    'concurrent 401s share refresh and retry with Bearer without demo identity',
    () async {
      var refreshes = 0;
      var attempts = 0;
      final api = AdminApi(
        client: MockClient((request) async {
          expect(request.headers.containsKey('X-User-Id'), false);
          if (request.url.path.endsWith('/login')) return ok(session());
          if (request.url.path.endsWith('/refresh')) {
            refreshes++;
            await Future<void>.delayed(const Duration(milliseconds: 20));
            return ok(session(token: 'renewed'));
          }
          attempts++;
          if (request.headers['Authorization'] == 'Bearer access') {
            return http.Response('{"detail":"expired"}', 401);
          }
          expect(request.headers['Authorization'], 'Bearer renewed');
          return ok([]);
        }),
      );
      await api.login('admin@example.test', 'password');
      await Future.wait([
        api.get('/admin/forum/reports'),
        api.get('/admin/forum/topics'),
      ]);
      expect(refreshes, 1);
      expect(attempts, 4);
    },
  );

  test(
    'revoked refresh clears the session and protected evidence uses Bearer',
    () async {
      var revoked = false;
      final api = AdminApi(
        client: MockClient((request) async {
          if (request.url.path.endsWith('/login')) return ok(session());
          if (!revoked && request.url.path.endsWith('/evidence')) {
            expect(request.headers['Authorization'], 'Bearer access');
            return http.Response.bytes(
              [137, 80, 78, 71],
              200,
              headers: {'content-type': 'image/png'},
            );
          }
          return http.Response('{"detail":"revoked"}', 401);
        }),
      );
      await api.login('admin@example.test', 'password');
      expect(
        await api.getBytes('/admin/doctor-verifications/doctor/evidence'),
        [137, 80, 78, 71],
      );
      revoked = true;
      await expectLater(
        api.get('/admin/forum/topics'),
        throwsA(isA<AdminApiException>()),
      );
      expect(api.isAuthenticated, false);
    },
  );

  testWidgets('portal initially requires a real login', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AdminWebApp()));
    expect(find.text('Quản trị MediTwin'), findsOneWidget);
    expect(find.text('Đăng nhập'), findsOneWidget);
    expect(find.text('Tổng quan cộng đồng'), findsNothing);
  });

  testWidgets(
    'doctor approval sends viewed revision and reloads stale applications',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const revision = '2026-10-16T06:00:00+00:00';
      var reads = 0;
      var reviewed = false;
      final api = AdminApi(
        client: MockClient((request) async {
          if (request.url.path.endsWith('/login')) return ok(session());
          if (request.url.path.endsWith('/evidence')) {
            return http.Response.bytes(
              base64Decode(
                'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGNgYGD4DwABBAEAX+XDSwAAAABJRU5ErkJggg==',
              ),
              200,
              headers: {'content-type': 'image/png'},
            );
          }
          if (request.url.path.endsWith('/review')) {
            reviewed = true;
            final body = jsonDecode(request.body) as Map;
            expect(body['expected_evidence_id'], 'evidence-1');
            expect(body['expected_updated_at'], revision);
            return http.Response(
              jsonEncode({
                'success': false,
                'error': {
                  'message':
                      'Hồ sơ vừa thay đổi. Vui lòng tải lại và xem giấy phép mới.',
                },
              }),
              409,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          reads++;
          return ok([
            {
              'id': 'doctor-1',
              'display_name': 'Bác sĩ kiểm thử',
              'status': 'pending',
              'evidence_id': 'evidence-1',
              'updated_at': revision,
            },
          ]);
        }),
      );
      await api.login('admin@example.test', 'password');
      await tester.pumpWidget(
        ProviderScope(
          overrides: [adminApiProvider.overrideWith((_) => api)],
          child: const MaterialApp(
            home: Scaffold(body: VerificationListScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ElevatedButton>(
              find.widgetWithText(ElevatedButton, 'Duyệt hồ sơ'),
            )
            .onPressed,
        isNull,
      );
      await tester.runAsync(() async {
        await tester.tap(find.text('Xem giấy phép'));
        await Future<void>.delayed(const Duration(milliseconds: 150));
      });
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(Dialog), findsOneWidget);
      await tester.tap(find.byTooltip('Đóng'));
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      });
      await tester.pumpAndSettle();
      await tester.tap(find.text('Duyệt hồ sơ'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(ElevatedButton, 'Duyệt hồ sơ'),
        ),
      );
      await tester.pumpAndSettle();
      expect(reviewed, true);
      expect(reads, 2);
      expect(
        find.text('Hồ sơ vừa thay đổi. Vui lòng tải lại và xem giấy phép mới.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'authenticated shell fits desktop and mobile with actual counters',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = AdminApi(
        client: MockClient((request) async {
          if (request.url.path.endsWith('/login')) return ok(session());
          return ok({
            'posts': 0,
            'comments': 0,
            'topics': 0,
            'pending_reports': 0,
            'pending_doctors': 0,
          });
        }),
      );
      await api.login('admin@example.test', 'password');
      for (final size in [const Size(1400, 900), const Size(390, 844)]) {
        tester.view.physicalSize = size;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [adminApiProvider.overrideWith((_) => api)],
            child: const AdminWebApp(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Tổng quan cộng đồng'), findsOneWidget);
        expect(find.text('Báo cáo chờ xử lý'), findsOneWidget);
        expect(find.text('Quản lý người dùng'), findsNothing);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'moderation loads a reported comment and sends recorded hide reason',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var hidden = false;
      final api = AdminApi(
        client: MockClient((request) async {
          if (request.url.path.endsWith('/login')) return ok(session());
          if (request.url.path.endsWith('/resolve')) {
            final body = jsonDecode(request.body) as Map;
            expect(body['action'], 'hide');
            expect(body['note'], 'Nội dung vi phạm quy định');
            expect(
              body['expected_target_updated_at'],
              '2026-10-16T06:00:00+00:00',
            );
            hidden = true;
            return ok({});
          }
          expect(request.url.queryParameters['status'], 'pending');
          return ok(
            hidden
                ? []
                : [
                    {
                      'id': 'report-1',
                      'target_type': 'comment',
                      'content': 'Bình luận cần kiểm tra',
                      'author': {'display_name': 'Tác giả'},
                      'reporter': {'display_name': 'Thành viên'},
                      'reason': 'Thông tin sai',
                      'status': 'pending',
                      'target_updated_at': '2026-10-16T06:00:00+00:00',
                      'created_at': '2026-10-16T06:00:00Z',
                    },
                  ],
          );
        }),
      );
      await api.login('admin@example.test', 'password');
      await tester.pumpWidget(
        ProviderScope(
          overrides: [adminApiProvider.overrideWith((_) => api)],
          child: const MaterialApp(
            home: Scaffold(body: ForumModerationScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Báo cáo bình luận'), findsOneWidget);
      await tester.tap(find.text('Ẩn nội dung'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField),
        'Nội dung vi phạm quy định',
      );
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(ElevatedButton, 'Ẩn nội dung'),
        ),
      );
      await tester.pumpAndSettle();
      expect(hidden, true);
      expect(find.text('Không có báo cáo trong bộ lọc này'), findsOneWidget);
    },
  );

  testWidgets(
    'stale moderation decision reloads the new content and keeps immutable history',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var reads = 0;
      final api = AdminApi(
        client: MockClient((request) async {
          if (request.url.path.endsWith('/login')) return ok(session());
          if (request.url.path.endsWith('/resolve')) {
            final body = jsonDecode(request.body) as Map;
            expect(body['action'], 'dismiss');
            expect(
              body['expected_target_updated_at'],
              '2026-10-16T06:00:00+00:00',
            );
            return http.Response(
              jsonEncode({
                'success': false,
                'error': {
                  'message':
                      'Nội dung đã thay đổi. Hãy xem lại trước khi xử lý.',
                },
              }),
              409,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          if (request.url.queryParameters['status'] == 'dismissed') {
            return ok([
              {
                'id': 'closed-report',
                'target_type': 'post',
                'content': 'Nội dung tại thời điểm đã xem xét',
                'status': 'dismissed',
                'reason': 'Đã kiểm tra',
                'resolution_note': 'Nội dung phù hợp',
                'resolution_snapshot': {
                  'content': 'Nội dung tại thời điểm đã xem xét',
                },
              },
            ]);
          }
          reads++;
          return ok([
            {
              'id': 'pending-report',
              'target_type': 'post',
              'content': reads == 1
                  ? 'Nội dung lần đầu'
                  : 'Nội dung vừa được sửa',
              'reason': 'Cần kiểm tra',
              'status': 'pending',
              'target_updated_at': reads == 1
                  ? '2026-10-16T06:00:00+00:00'
                  : '2026-10-16T07:00:00+00:00',
            },
          ]);
        }),
      );
      await api.login('admin@example.test', 'password');
      await tester.pumpWidget(
        ProviderScope(
          overrides: [adminApiProvider.overrideWith((_) => api)],
          child: const MaterialApp(
            home: Scaffold(body: ForumModerationScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Nội dung lần đầu'), findsOneWidget);
      await tester.tap(find.text('Bỏ qua báo cáo'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField),
        'Đã kiểm tra nội dung',
      );
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(ElevatedButton, 'Bỏ qua báo cáo'),
        ),
      );
      await tester.pumpAndSettle();
      expect(reads, 2);
      expect(find.text('Nội dung vừa được sửa'), findsOneWidget);
      expect(
        find.text('Nội dung đã thay đổi. Hãy xem lại trước khi xử lý.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Đã bỏ qua'));
      await tester.pumpAndSettle();
      expect(find.text('Nội dung tại thời điểm đã xem xét'), findsOneWidget);
      expect(find.text('Nội dung vừa được sửa'), findsNothing);
      expect(find.text('Bỏ qua báo cáo'), findsNothing);
    },
  );

  testWidgets('topic save failure keeps user input and displays server reason', (
    tester,
  ) async {
    final api = AdminApi(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/login')) return ok(session());
        if (request.method == 'POST') {
          return http.Response(
            '{"success":false,"error":{"code":"409","message":"Tên chuyên mục đã tồn tại"}}',
            409,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return ok([]);
      }),
    );
    await api.login('admin@example.test', 'password');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [adminApiProvider.overrideWith((_) => api)],
        child: const MaterialApp(
          home: Scaffold(body: AdminSettingsTopicsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thêm chuyên mục'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Sức khỏe');
    await tester.tap(find.text('Lưu chuyên mục'));
    await tester.pumpAndSettle();
    expect(find.text('Tên chuyên mục đã tồn tại'), findsOneWidget);
    expect(find.text('Sức khỏe'), findsOneWidget);
  });
}
