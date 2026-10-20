import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:sqflite/sqflite.dart';

import '../database/local_database.dart';
import 'firebase_session_service.dart';

/// Drains the existing SQLite outbox using verified identity. Offline writes stay pending.
class MobileSyncService {
  static Future<void>? _running;
  static String? lastError;
  static final changes = StreamController<void>.broadcast();

  static Future<void> _pull(Database db, String profileId, String token) async {
    final cursorKey = 'system:$profileId';
    var cursor =
        ((await db.query(
              'sync_cursor',
              where: 'stream = ?',
              whereArgs: [cursorKey],
            )).firstOrNull?['server_seq']
            as int?) ??
        0;
    var changed = false;
    for (var page = 0; page < 50; page++) {
      final response = await http
          .get(
            Uri.parse(
              '${FirebaseSessionService.apiUrl}/sync/pull?profileID=$profileId&cursor=$cursor&limit=100',
            ),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw StateError('Chưa kéo được dữ liệu từ backend');
      }
      final result = jsonDecode(response.body) as Map<String, dynamic>;
      final records = result['data'] as List;
      await db.transaction((tx) async {
        await tx.update('sync_runtime', {
          'suppress_outbox': 1,
        }, where: 'singleton_id = 1');
        for (final record in records) {
          final table = (record['entityType'] as String).split('.').last;
          const allowed = {
            'profiles',
            'cabinets',
            'stock_lots',
            'stock_movements',
            'prescriptions',
            'prescription_items',
            'schedule_rules',
            'schedule_times',
            'dose_occurrences',
            'intake_events',
          };
          if (!allowed.contains(table)) continue;
          final id = record['entityId'] as String;
          final pending = await tx.query(
            'mutation_queue',
            columns: ['mutation_id'],
            where: 'entity_id = ? AND status IN (?, ?, ?)',
            whereArgs: [id, 'pending', 'sending', 'conflict'],
            limit: 1,
          );
          if (pending.isNotEmpty) continue;
          final existing = await tx.query(
            table,
            where: 'id = ?',
            whereArgs: [id],
          );
          final columns = (await tx.rawQuery(
            'PRAGMA table_info($table)',
          )).map((c) => c['name']).toSet();
          final payload = Map<String, dynamic>.from(record['payload'] as Map);
          if (payload.containsKey('weekdays')) {
            payload['weekdays_json'] = payload['weekdays'] == null
                ? null
                : payload['weekdays'] is String
                ? payload['weekdays']
                : jsonEncode(payload['weekdays']);
          }
          final values = <String, Object?>{'id': id};
          for (final entry in payload.entries) {
            if (!columns.contains(entry.key)) continue;
            var value = entry.value;
            if (value is bool) value = value ? 1 : 0;
            if (value is String &&
                (entry.key.endsWith('_at') || entry.key == 'scheduled_for')) {
              value = DateTime.parse(value).toUtc().toIso8601String();
            }
            if (entry.key == 'local_time' && value is String) {
              value = value.substring(0, 5);
            }
            values[entry.key] = value as Object?;
          }
          if (columns.contains('row_version')) {
            values['row_version'] = record['rowVersion'] ?? 1;
          }
          if (record['operation'] == 'delete') {
            if (existing.isEmpty) continue;
            if (columns.contains('deleted_at')) {
              values['deleted_at'] = DateTime.now().toUtc().toIso8601String();
            }
          }
          if (columns.contains('updated_at')) {
            values.putIfAbsent(
              'updated_at',
              () => DateTime.now().toUtc().toIso8601String(),
            );
          }
          if (table == 'intake_events' && values['mutation_id'] != null) {
            final matching = await tx.query(
              table,
              where: 'device_id = ? AND mutation_id = ?',
              whereArgs: [values['device_id'], values['mutation_id']],
            );
            if (matching.isNotEmpty && matching.single['id'] != id) {
              // Adopt the canonical event ID during remote apply, retaining its local stock link.
              await tx.update(
                'stock_movements',
                {'intake_event_id': id},
                where: 'intake_event_id = ?',
                whereArgs: [matching.single['id']],
              );
              await tx.update(
                table,
                values,
                where: 'id = ?',
                whereArgs: [matching.single['id']],
              );
              changed = true;
              continue;
            }
          }
          if (table == 'stock_movements' && values['intake_event_id'] != null) {
            final matching = await tx.query(
              table,
              where: 'intake_event_id = ?',
              whereArgs: [values['intake_event_id']],
            );
            if (matching.isNotEmpty) {
              continue; // Local intake already created this one ledger movement.
            }
          }
          if (existing.isEmpty) {
            await tx.insert(table, values);
          } else {
            await tx.update(table, values, where: 'id = ?', whereArgs: [id]);
          }
          changed = true;
        }
        cursor = result['meta']['cursor'] as int;
        await tx.insert('sync_cursor', {
          'stream': cursorKey,
          'server_seq': cursor,
          'pulled_at': DateTime.now().toUtc().toIso8601String(),
        }, conflictAlgorithm: ConflictAlgorithm.replace);
        await tx.update('sync_runtime', {
          'suppress_outbox': 0,
        }, where: 'singleton_id = 1');
      });
      if (result['meta']['hasMore'] != true) break;
    }
    if (changed) changes.add(null);
  }

  static Future<void> flush() =>
      _running ??= _flush().whenComplete(() => _running = null);

  static Future<void> _flush() async {
    final account = FirebaseSessionService.current;
    final token = await FirebaseSessionService.accessToken();
    if (account == null || token == null) return;
    try {
      final db = await LocalDatabase.instance.database;
      final identity = await db.query('app_identity');
      if (identity.isEmpty || identity.single['user_id'] != account.id) return;
      final deviceId = identity.single['device_id'];
      for (var page = 0; page < 50; page++) {
        final rows = await db.rawQuery(
          '''SELECT * FROM mutation_queue
          WHERE status IN ('pending', 'sending') AND device_id = ? AND
          (json_extract(payload, '\$.profile_id') = ? OR
           (entity_type = 'health.profiles' AND entity_id = ?))
          ORDER BY occurred_at, rowid LIMIT 100''',
          [deviceId, account.profileId, account.profileId],
        );
        if (rows.isEmpty) {
          await _pull(db, account.profileId!, token);
          lastError = null;
          return;
        }
        final response = await http
            .post(
              Uri.parse('${FirebaseSessionService.apiUrl}/sync/batch'),
              headers: {
                'Authorization': 'Bearer $token',
                'Content-Type': 'application/json',
              },
              body: jsonEncode({
                'deviceId': deviceId,
                'mutations': rows
                    .map(
                      (r) => {
                        'mutationId': r['mutation_id'],
                        'entityType': r['entity_type'],
                        'entityId': r['entity_id'],
                        'operation': r['operation'],
                        'baseVersion': r['base_version'],
                        'patch': jsonDecode(r['payload'] as String),
                      },
                    )
                    .toList(),
              }),
            )
            .timeout(const Duration(seconds: 15));
        if (response.statusCode != 200) {
          throw StateError('Đồng bộ chưa thành công (${response.statusCode})');
        }
        final results =
            (jsonDecode(response.body) as Map<String, dynamic>)['data'] as List;
        await db.transaction((tx) async {
          for (final result in results) {
            await tx.rawUpdate(
              '''UPDATE mutation_queue SET status = ?, attempt_count = attempt_count + 1,
              last_error = ? WHERE mutation_id = ?''',
              [result['status'], result['errorCode'], result['mutationId']],
            );
          }
        });
        final failed = results.where((r) => r['status'] != 'applied');
        if (failed.isNotEmpty) {
          lastError = 'Có ${failed.length} thay đổi cần xử lý xung đột đồng bộ';
          return;
        }
      }
    } catch (_) {
      lastError =
          'Chưa kết nối backend; dữ liệu đã lưu trên máy và sẽ tự gửi lại';
    }
  }
}
