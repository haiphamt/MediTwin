import 'dart:convert';
import 'dart:io';

import 'package:admin_web/main.dart';
import 'package:admin_web/core/network/admin_api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('vi');
    // Match the app's platform font fallback instead of the square Ahem test font.
    final sdk = Platform.environment['FLUTTER_ROOT']!;
    final bytes = await File(
      '$sdk/bin/cache/artifacts/material_fonts/roboto-regular.ttf',
    ).readAsBytes();
    for (final family in ['Roboto', 'Inter', 'PlusJakartaSans']) {
      await (FontLoader(
        family,
      )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  http.Response ok(dynamic data) => http.Response(
    jsonEncode({'success': true, 'data': data}),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  Future<AdminApi> sessionApi({
    Future<http.Response> Function(http.Request)? handle,
  }) async {
    final api = AdminApi(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/login')) {
          return ok({
            'access_token': 'qa-admin',
            'refresh_token': 'qa-refresh',
            'user': {
              'id': 'qa-admin',
              'role': 'admin',
              'display_name': 'QA',
              'email': 'qa@example.invalid',
            },
          });
        }
        if (handle != null) return handle(request);
        if (request.url.path.endsWith('/overview')) {
          return ok({
            'posts': 0,
            'comments': 0,
            'topics': 0,
            'pending_reports': 0,
            'pending_doctors': 0,
          });
        }
        return ok([]);
      }),
    );
    await api.login('qa@example.invalid', 'qa-password');
    return api;
  }

  Future<ProviderContainer> openApp(
    WidgetTester tester, {
    AdminApi? api,
  }) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    api ??= await sessionApi();
    final container = ProviderContainer(
      overrides: [adminApiProvider.overrideWith((_) => api!)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const AdminWebApp(),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> navigate(WidgetTester tester, String title) async {
    await tester.tap(find.byTooltip(title));
    await tester.pumpAndSettle();
  }

  testWidgets('existing admin sections load without runtime exceptions', (
    tester,
  ) async {
    await openApp(tester);
    for (final title in [
      'Xác minh bác sĩ',
      'Kiểm duyệt forum',
      'Chuyên mục forum',
      'Tổng quan',
    ]) {
      await navigate(tester, title);
      expect(tester.takeException(), isNull, reason: title);
    }
  });

  testWidgets(
    'doctor rejection requires a reason and updates the mock workflow',
    (tester) async {
      var rejected = false;
      final api = await sessionApi(
        handle: (request) async {
          if (request.url.path.endsWith('/review')) {
            final body = jsonDecode(request.body) as Map;
            expect(body['action'], 'reject');
            expect(body['reason'], 'QA: cần bổ sung chứng chỉ');
            rejected = true;
            return ok({});
          }
          if (request.url.path.endsWith('/overview')) {
            return ok({
              'posts': 0,
              'comments': 0,
              'topics': 0,
              'pending_reports': 0,
              'pending_doctors': 1,
            });
          }
          if (request.url.path.endsWith('/doctor-verifications')) {
            return ok(
              rejected
                  ? []
                  : [
                      {
                        'id': 'qa-doctor',
                        'display_name': 'Bác sĩ QA',
                        'status': 'pending',
                      },
                    ],
            );
          }
          return ok([]);
        },
      );
      await openApp(tester, api: api);
      await navigate(tester, 'Xác minh bác sĩ');
      await tester.tap(find.text('Từ chối'));
      await tester.pumpAndSettle();
      final confirm = find.widgetWithText(ElevatedButton, 'Từ chối hồ sơ');
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(find.text('Nhập lý do ít nhất 5 ký tự.'), findsOneWidget);
      expect(rejected, false);
      await tester.enterText(
        find.byType(TextFormField),
        'QA: cần bổ sung chứng chỉ',
      );
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(rejected, true);
      expect(tester.takeException(), isNull);
    },
  );
}
