import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:meditwin/core/auth/auth_session.dart';

Map<String, dynamic> sessionData(String access) => {
  'access_token': access,
  'refresh_token': 'refresh-$access',
  'user': {'id': 'patient-id', 'role': 'patient', 'display_name': 'Patient'},
};

http.Response ok(Object data) => http.Response(
  jsonEncode({'success': true, 'data': data}),
  200,
  headers: {'content-type': 'application/json'},
);

void main() {
  test(
    'Firebase exchange session uses one API prefix and retains profile across refresh',
    () async {
      final requests = <http.Request>[];
      final session = AuthSession(
        baseUrl: 'http://test.local/api/v1/',
        client: MockClient((request) async {
          requests.add(request);
          if (request.url.path.endsWith('/refresh')) {
            return ok(sessionData('renewed'));
          }
          return ok({'profileID': 'profile-id'});
        }),
      );
      addTearDown(session.dispose);
      await session.acceptExternalSession(sessionData('exchanged'));
      session.attachProfile('profile-id');
      await session.request('POST', '/auth/mobile-profile');
      expect(requests.single.url.path, '/api/v1/auth/mobile-profile');
      expect(requests.single.headers['Authorization'], 'Bearer exchanged');
      expect(await session.refresh(), true);
      expect(session.user!['profile_id'], 'profile-id');
      expect(session.accessToken, 'renewed');
      session.clear();
      expect(await session.validAccessToken(), isNull);
    },
  );

  test('expired mobile/chat bearer refreshes before sending', () async {
    final payload = base64Url
        .encode(utf8.encode(jsonEncode({'exp': 1})))
        .replaceAll('=', '');
    var refreshes = 0;
    final session = AuthSession(
      client: MockClient((request) async {
        expect(request.url.path, '/api/v1/auth/refresh');
        refreshes++;
        return ok(sessionData('renewed'));
      }),
    );
    addTearDown(session.dispose);
    await session.acceptExternalSession(
      sessionData('header.$payload.signature'),
    );
    expect(await session.validAccessToken(), 'renewed');
    expect(refreshes, 1);
  });
}
