import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:meditwin/core/auth/auth_session.dart';
import 'package:meditwin/features/home/data/repositories/adherence_repository.dart';
import 'package:meditwin/features/home/domain/models/adherence_summary.dart';
import 'package:meditwin/features/home/presentation/providers/adherence_provider.dart';
import 'package:meditwin/features/home/presentation/widgets/adherence_streak_card.dart';
import 'package:meditwin/features/home/presentation/widgets/medication_frequency_chart_section.dart';
import 'package:meditwin/features/medicine/data/repositories/remote_medicine_repository.dart';

void main() {
  final now = DateTime.utc(2026, 11, 3, 5);
  late List<Map<String, Object?>> doses;
  late List<Map<String, Object?>> events;
  void dose(
    String id,
    int offset, {
    bool taken = true,
    String status = 'scheduled',
    int hour = 1,
  }) {
    final due = DateTime.utc(2026, 11, 3 + offset, hour);
    doses.add({
      'id': id,
      'scheduled_for': due.toIso8601String(),
      'status': status,
    });
    if (taken) {
      events.add({
        'id': 'e$id',
        'occurrence_id': id,
        'event_type': 'taken',
        'actual_at': due.toIso8601String(),
        'created_at': due.toIso8601String(),
      });
    }
  }

  AdherenceSummary summary() => AdherenceSummary.fromLocal(
    occurrences: doses,
    events: events,
    clock: now,
  );
  setUp(() {
    doses = [];
    events = [];
  });

  test('empty data is zero with no fabricated compliance', () {
    final result = summary();
    expect(result.currentStreak, 0);
    expect(result.days, hasLength(30));
    expect(result.days.every((d) => d.rate == null), isTrue);
  });
  test(
    'all doses required; pending today keeps previous chain and future doses excluded from rate',
    () {
      dose('a', -2);
      dose('b', -1);
      dose('c', 0);
      dose('d', 0, taken: false, hour: 13);
      final result = summary();
      expect(result.currentStreak, 2);
      expect(result.days.last.scheduled, 2);
      expect(result.days.last.rate, 1.0);
      expect(result.days.last.completed, isFalse);
    },
  );
  test('a missed day breaks the chain; no-schedule days are neutral', () {
    dose('a', -4);
    dose('b', -3);
    dose('c', -1, taken: false);
    dose('d', 0);
    expect(summary().currentStreak, 1);
    expect(summary().longestStreak, 2);
    doses.removeAt(2);
    expect(summary().currentStreak, 3);
  });
  test(
    'cancelled, deleted, future and status-only taken never earn credit',
    () {
      dose('a', -4);
      dose('b', -3, taken: false, status: 'cancelled');
      dose('c', -2, taken: false);
      doses.last['deleted_at'] = now.toIso8601String();
      dose('d', 1);
      dose('e', 0, taken: false, status: 'taken');
      expect(summary().currentStreak, 1);
      expect(summary().days.last.taken, 0);
    },
  );
  test('latest void overrides credit and explicit skip breaks today', () {
    dose('a', -1);
    dose('b', 0);
    events.add({
      'id': 'void',
      'occurrence_id': 'b',
      'event_type': 'void',
      'created_at': now.toIso8601String(),
    });
    expect(summary().currentStreak, 1);
    events.last['event_type'] = 'skipped';
    expect(summary().currentStreak, 0);
    expect(summary().hasMissedDoseToday, isTrue);
  });
  test('UTC midnight boundary is grouped by Vietnam day', () {
    dose('a', -1, hour: 18);
    expect(summary().days.last.taken, 1);
    expect(summary().days[28].scheduled, 0);
  });
  test('adherence reads preserve the notification timezone', () {
    summary();
    final location = tz.getLocation('America/New_York');
    tz.setLocalLocation(location);
    summary();
    expect(tz.local, same(location));
  });
  test('backend request carries auth and authorized profile', () async {
    final session = AuthSession(
      baseUrl: 'http://example.invalid',
      client: MockClient((request) async {
        expect(request.headers['Authorization'], 'Bearer test');
        expect(request.url.path, '/api/v1/medications/adherence');
        expect(request.url.queryParameters['profileID'], 'profile-a');
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {'currentStreak': 3, 'longestStreak': 8, 'days': []},
          }),
          200,
        );
      }),
    )..accessToken = 'test';
    addTearDown(session.dispose);
    final result = await AdherenceRepository(
      session: session,
    ).fetch('profile-a');
    expect(result.currentStreak, 3);
    expect(result.isLocal, isFalse);
  });
  test('web intake uses persistent command and reports rejection', () async {
    authSession.accessToken = 'opaque-test';
    addTearDown(authSession.clear);
    var rejected = false;
    final repo = RemoteMedicineRepository(
      userId: 'user',
      displayName: 'QA',
      serverProfileId: 'profile',
      client: MockClient((request) async {
        final body = jsonDecode(request.body) as Map;
        final mutation = (body['mutations'] as List).single as Map;
        expect(mutation['entityType'], 'medication.record_intake');
        expect(mutation['entityId'], 'dose-a');
        expect((mutation['patch'] as Map)['profile_id'], 'profile');
        return http.Response(
          jsonEncode({
            'success': true,
            'data': [
              {'status': rejected ? 'rejected' : 'applied'},
            ],
          }),
          200,
        );
      }),
    );
    await repo.takeOccurrence('dose-a');
    rejected = true;
    await expectLater(repo.takeOccurrence('dose-a'), throwsStateError);
  });
  testWidgets('real streak and chart fit 320dp at large text scale', (
    tester,
  ) async {
    dose('a', 0);
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [adherenceProvider.overrideWith((ref) async => summary())],
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(2),
            ),
            child: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: const [
                    AdherenceStreakCard(),
                    MedicationFrequencyChartSection(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('1 ngày 🔥'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
