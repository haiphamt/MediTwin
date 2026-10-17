import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:meditwin/core/auth/auth_session.dart';

Map<String, dynamic> tokens(String access, {String role = 'patient'}) => {
  'access_token': access,
  'refresh_token': 'refresh-$access',
  'expires_in': 900,
  'token_type': 'bearer',
  'user': {
    'id': 'real-user-id',
    'email': 'member@example.org',
    'display_name': 'Thành viên',
    'role': role,
    'status': 'active',
    'verification_status': null,
  },
};
http.Response reply(dynamic data, [int status = 200]) => http.Response.bytes(
  utf8.encode(
    jsonEncode(
      status < 400 ? {'success': true, 'data': data} : {'detail': data},
    ),
  ),
  status,
);

void main() {
  test(
    'sign-in accepts real response; simultaneous expiry refreshes once and retries bearer',
    () async {
      var refreshes = 0;
      final session = AuthSession(
        baseUrl: 'http://test.local/',
        client: MockClient((request) async {
          expect(request.headers.containsKey('X-User-Id'), isFalse);
          if (request.url.path.endsWith('/login')) {
            expect(jsonDecode(request.body)['email'], 'member@example.org');
            expect(jsonDecode(request.body)['password'], 'password-for-test');
            return reply(tokens('initial'));
          }
          if (request.url.path.endsWith('/refresh')) {
            refreshes++;
            expect(
              jsonDecode(request.body)['refresh_token'],
              'refresh-initial',
            );
            await Future<void>.delayed(Duration.zero);
            return reply(tokens('renewed'));
          }
          if (request.headers['Authorization'] == 'Bearer initial') {
            return reply('expired', 401);
          }
          expect(request.headers['Authorization'], 'Bearer renewed');
          return reply([
            {'id': 'topic'},
          ]);
        }),
      );
      addTearDown(session.dispose);
      await session.login(' member@example.org ', 'password-for-test');
      expect(session.isLoggedIn, isTrue);
      final result = await Future.wait([
        session.request('GET', '/forum/topics'),
        session.request('GET', '/forum/topics'),
      ]);
      expect(refreshes, 1);
      expect(result.first, [
        {'id': 'topic'},
      ]);
      expect(session.user!['display_name'], 'Thành viên');
    },
  );

  test(
    'anonymous requests never send network; rejected refresh clears authenticated state',
    () async {
      var requests = 0;
      final session = AuthSession(
        client: MockClient((request) async {
          requests++;
          if (request.url.path.endsWith('/login')) {
            return reply(tokens('initial'));
          }
          return reply('Phiên đăng nhập không còn hiệu lực.', 401);
        }),
      );
      addTearDown(session.dispose);
      await expectLater(
        session.request('GET', '/forum/topics'),
        throwsA(isA<SessionException>()),
      );
      expect(requests, 0);
      await session.login('member@example.org', 'password-for-test');
      await expectLater(
        session.request('GET', '/forum/topics'),
        throwsA(isA<SessionException>()),
      );
      expect(session.isLoggedIn, isFalse);
      expect(session.accessToken, isNull);
      expect(session.user, isNull);
    },
  );

  test('logout prevents late refresh from restoring credentials', () async {
    final refreshReply = Completer<http.Response>();
    final session = AuthSession(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/login')) {
          return reply(tokens('initial'));
        }
        if (request.url.path.endsWith('/refresh')) return refreshReply.future;
        return reply({'revoked': true});
      }),
    );
    addTearDown(session.dispose);
    await session.login('member@example.org', 'password-for-test');
    final refreshing = session.refresh();
    await Future<void>.delayed(Duration.zero);
    await session.logout();
    refreshReply.complete(reply(tokens('late')));
    expect(await refreshing, isFalse);
    expect(session.isLoggedIn, isFalse);
    expect(session.accessToken, isNull);
  });

  test(
    'wrong application role revokes returned session and never signs in',
    () async {
      var revocations = 0;
      final session = AuthSession(
        client: MockClient((request) async {
          if (request.url.path.endsWith('/logout')) {
            revocations++;
            return reply(null);
          }
          return reply(tokens('admin-token', role: 'admin'));
        }),
      );
      addTearDown(session.dispose);
      await expectLater(
        session.login(
          'member@example.org',
          'password-for-test',
          role: 'patient',
        ),
        throwsA(isA<SessionException>()),
      );
      expect(revocations, 1);
      expect(session.isLoggedIn, isFalse);
    },
  );

  test('content policy errors keep actual server explanation', () async {
    final session = AuthSession(
      client: MockClient(
        (request) async => request.url.path.endsWith('/login')
            ? reply(tokens('initial'))
            : reply('Nội dung vi phạm quy tắc cộng đồng.', 422),
      ),
    );
    addTearDown(session.dispose);
    await session.login('member@example.org', 'password-for-test');
    await expectLater(
      session.request('POST', '/forum/posts', body: {'content': 'blocked'}),
      throwsA(
        isA<SessionException>().having(
          (error) => error.message,
          'message',
          contains('quy tắc cộng đồng'),
        ),
      ),
    );
  });
}
