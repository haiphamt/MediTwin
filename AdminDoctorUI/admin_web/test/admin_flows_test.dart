import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:admin_web/main.dart';
import 'package:admin_web/core/network/admin_api.dart';
import 'package:admin_web/features/user_management/presentation/screens/user_management_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:admin_web/features/user_management/presentation/providers/user_list_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

// Avatar transport is outside these widget tests; return a valid local image.
class _Images extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _ImageClient();
}

class _ImageClient implements HttpClient {
  @override
  bool autoUncompress = true;
  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _ImageRequest();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
  @override
  void close({bool force = false}) {}
}

class _ImageRequest implements HttpClientRequest {
  @override
  Future<HttpClientResponse> close() async => _ImageResponse();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ImageResponse extends Stream<List<int>> implements HttpClientResponse {
  final bytes = base64Decode(
    'R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7',
  );
  @override
  int get statusCode => 200;
  @override
  int get contentLength => bytes.length;
  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;
  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream.value(bytes).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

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
    bool legacyUsers = false,
  }) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    api ??= await sessionApi();
    final previous = HttpOverrides.current;
    HttpOverrides.global = _Images();
    addTearDown(() => HttpOverrides.global = previous);
    final container = ProviderContainer(
      overrides: [adminApiProvider.overrideWith((_) => api!)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: legacyUsers
            ? const MaterialApp(home: UserManagementScreen())
            : const AdminWebApp(),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> navigate(WidgetTester tester, String title) async {
    await tester.tap(find.byTooltip(title));
    await tester.pumpAndSettle();
  }

  Future<void> finishAction(
    WidgetTester tester,
    bool Function() processing,
  ) async {
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (!processing()) {
        await tester.pumpAndSettle();
        return;
      }
    }
    fail('The admin action did not complete');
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

  testWidgets('user locking requires confirmation and changes the mock state', (
    tester,
  ) async {
    final container = await openApp(tester, legacyUsers: true);
    final user = container
        .read(userListProvider)
        .users
        .firstWhere((user) => user.status == 'active');
    await tester.tap(find.byTooltip('Khóa tài khoản').first);
    await tester.pumpAndSettle();
    expect(find.text('Khóa tài khoản người dùng'), findsOneWidget);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Khóa ngay'));
    await finishAction(
      tester,
      () => container.read(userListProvider).isProcessing,
    );
    expect(
      container
          .read(userListProvider)
          .users
          .firstWhere((entry) => entry.userId == user.userId)
          .status,
      'disabled',
    );
    expect(tester.takeException(), isNull);
  });
}
