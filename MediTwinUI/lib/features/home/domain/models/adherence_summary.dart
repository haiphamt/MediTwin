import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class AdherenceDay {
  const AdherenceDay({
    required this.date,
    this.scheduled = 0,
    this.due = 0,
    this.taken = 0,
    this.missed = 0,
  });
  final String date;
  final int scheduled, due, taken, missed;
  bool get completed => scheduled > 0 && taken == scheduled;
  double? get rate => due == 0 ? null : taken / due;
  factory AdherenceDay.fromJson(Map<String, dynamic> json) => AdherenceDay(
    date: json['date'] as String,
    scheduled: json['scheduledCount'] as int,
    due: json['dueCount'] as int,
    taken: json['takenCount'] as int,
    missed: json['missedCount'] as int,
  );
}

class AdherenceSummary {
  const AdherenceSummary({
    required this.currentStreak,
    required this.longestStreak,
    required this.days,
    this.isLocal = false,
    this.hasPendingChanges = false,
  });
  final int currentStreak, longestStreak;
  final List<AdherenceDay> days;
  final bool isLocal, hasPendingChanges;
  bool get hasMissedDoseToday => days.isNotEmpty && days.last.missed > 0;
  factory AdherenceSummary.fromJson(Map<String, dynamic> json) =>
      AdherenceSummary(
        currentStreak: json['currentStreak'] as int,
        longestStreak: json['longestStreak'] as int,
        days: (json['days'] as List)
            .map(
              (d) => AdherenceDay.fromJson(Map<String, dynamic>.from(d as Map)),
            )
            .toList(),
      );

  // Same rules as the server: complete prescribed days earn credit; rest days
  // are neutral; today's unfinished doses retain yesterday's streak. A closed
  // missed/skipped dose breaks it. Only the latest intake event earns credit.
  static AdherenceSummary fromLocal({
    required List<Map<String, Object?>> occurrences,
    required List<Map<String, Object?>> events,
    DateTime? clock,
    bool hasPendingChanges = false,
  }) {
    if (!tz.timeZoneDatabase.isInitialized) {
      tzdata.initializeTimeZones();
    }
    final zone = tz.getLocation('Asia/Ho_Chi_Minh');
    final now = clock ?? DateTime.now();
    final today = tz.TZDateTime.from(now, zone);
    String key(DateTime date) => date.toIso8601String().substring(0, 10);
    final todayKey = key(today);
    final latest = <String, Map<String, Object?>>{};
    for (final event in events) {
      final id = event['occurrence_id'] as String;
      final previous = latest[id];
      final created = DateTime.parse(event['created_at'] as String);
      final comparison = previous == null
          ? 1
          : created.compareTo(DateTime.parse(previous['created_at'] as String));
      if (comparison > 0 ||
          (comparison == 0 &&
              (event['id'] as String).compareTo(previous!['id'] as String) >
                  0)) {
        latest[id] = event;
      }
    }
    final grouped = <String, List<int>>{};
    for (final occurrence in occurrences) {
      if (occurrence['deleted_at'] != null ||
          occurrence['status'] == 'cancelled') {
        continue;
      }
      final due = DateTime.parse(occurrence['scheduled_for'] as String);
      final date = key(tz.TZDateTime.from(due, zone));
      if (date.compareTo(todayKey) > 0) continue;
      final event = latest[occurrence['id']];
      final actual = event?['actual_at'] as String?;
      final taken =
          event != null &&
          const {'taken', 'taken_late'}.contains(event['event_type']) &&
          actual != null &&
          !DateTime.parse(actual).isAfter(now);
      final counts = grouped.putIfAbsent(date, () => [0, 0, 0, 0]);
      counts[0]++;
      if (!due.isAfter(now) || taken) counts[1]++;
      if (taken) counts[2]++;
      if (!taken &&
          (date.compareTo(todayKey) < 0 ||
              const {'missed', 'skipped'}.contains(occurrence['status']) ||
              event?['event_type'] == 'skipped')) {
        counts[3]++;
      }
    }
    final days = <String, AdherenceDay>{};
    var current = 0;
    var longest = 0;
    for (final date in grouped.keys.toList()..sort()) {
      final count = grouped[date]!;
      final day = AdherenceDay(
        date: date,
        scheduled: count[0],
        due: count[1],
        taken: count[2],
        missed: count[3],
      );
      days[date] = day;
      if (day.completed) {
        current++;
        if (current > longest) longest = current;
      } else if (date != todayKey || day.missed > 0) {
        current = 0;
      }
    }
    return AdherenceSummary(
      currentStreak: current,
      longestStreak: longest,
      isLocal: true,
      hasPendingChanges: hasPendingChanges,
      days: List.generate(30, (index) {
        final date = key(
          tz.TZDateTime(zone, today.year, today.month, today.day - 29 + index),
        );
        return days[date] ?? AdherenceDay(date: date);
      }),
    );
  }
}
