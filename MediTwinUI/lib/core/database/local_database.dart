import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Quản lý kết nối và vòng đời Cơ sở dữ liệu SQLite cục bộ (Local-First Engine).
/// Tự động thực thi các tệp di chuyển (migrations) từ 001 đến 005.
class LocalDatabase {
  LocalDatabase._internal();
  static final LocalDatabase instance = LocalDatabase._internal();

  Database? _database;
  Future<Database>? _opening;
  DatabaseFactory? _customFactory;

  /// Danh sách các tệp di chuyển theo thứ tự tuần tự
  static const List<String> migrationFiles = [
    '001_initial.sql',
    '002_core_outbox.sql',
    '003_event_invariants.sql',
    '004_ocr_projection.sql',
    '005_stock_source.sql',
  ];

  /// Cho phép thiết lập DatabaseFactory tùy biến (phục vụ Unit Test với sqflite_common_ffi)
  void setDatabaseFactory(DatabaseFactory factory) {
    _customFactory = factory;
  }

  /// Trả về instance Database đang hoạt động
  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    try {
      return _database = await (_opening ??= _initDatabase());
    } finally {
      _opening = null;
    }
  }

  /// Khởi tạo database, hỗ trợ inMemory cho Unit Test
  Future<Database> initDatabase({
    bool inMemory = false,
    String? customPath,
    DatabaseFactory? factory,
  }) async {
    if (factory != null) {
      _customFactory = factory;
    }
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
    _database = await _initDatabase(inMemory: inMemory, customPath: customPath);
    return _database!;
  }

  Future<Database> _initDatabase({
    bool inMemory = false,
    String? customPath,
  }) async {
    final effectiveFactory = _customFactory ?? databaseFactory;

    String path;
    if (inMemory) {
      path = inMemoryDatabasePath;
    } else if (customPath != null) {
      path = customPath;
    } else {
      final dbFolder = await effectiveFactory.getDatabasesPath();
      path = join(dbFolder, 'meditwin_local.db');
    }

    return await effectiveFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 5,
        onConfigure: (db) async {
          // Bắt buộc bật foreign keys cho mọi phiên kết nối
          await db.execute('PRAGMA foreign_keys = ON;');
        },
        onCreate: (db, version) async {
          await _runMigrations(db, fromVersion: 0, toVersion: version);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          await _runMigrations(
            db,
            fromVersion: oldVersion,
            toVersion: newVersion,
          );
        },
      ),
    );
  }

  Future<void> _runMigrations(
    Database db, {
    required int fromVersion,
    required int toVersion,
  }) async {
    for (int i = fromVersion; i < toVersion && i < migrationFiles.length; i++) {
      final fileName = migrationFiles[i];
      final sqlContent = await _loadMigrationSql(fileName);
      final statements = splitSqlStatements(sqlContent);

      for (final stmt in statements) {
        final trimmed = stmt.trim();
        if (trimmed.isNotEmpty) {
          // Bỏ qua các lệnh PRAGMA không phù hợp trong transaction hoặc đã cấu hình ở onConfigure
          if (trimmed.toUpperCase().startsWith('PRAGMA JOURNAL_MODE')) {
            continue;
          }
          await db.execute(trimmed);
        }
      }
    }
  }

  /// Đọc nội dung tệp di chuyển từ Flutter Asset hoặc File System dự phòng
  Future<String> _loadMigrationSql(String fileName) async {
    try {
      return await rootBundle.loadString('assets/migrations/$fileName');
    } catch (_) {
      // Tìm kiếm dự phòng theo đường dẫn tệp trực tiếp (cho môi trường test không có AssetBundle)
      final candidates = [
        'assets/migrations/$fileName',
        'MediTwinUI/assets/migrations/$fileName',
        '../assets/migrations/$fileName',
        'database/sqlite/migrations/$fileName',
        '../database/sqlite/migrations/$fileName',
        'd:/AISC26/database/sqlite/migrations/$fileName',
      ];
      for (final p in candidates) {
        final f = File(p);
        if (f.existsSync()) {
          return f.readAsStringSync();
        }
      }
      throw StateError('Không tìm thấy tệp migration: $fileName');
    }
  }

  /// Phân tách các câu lệnh SQL an toàn, nhận biết Trigger block (BEGIN ... END) và chú thích
  static List<String> splitSqlStatements(String sql) {
    final statements = <String>[];
    final buffer = StringBuffer();
    bool inSingleQuote = false;
    bool inDoubleQuote = false;
    bool inLineComment = false;
    bool inBlockComment = false;
    int blockDepth = 0;

    final length = sql.length;
    for (int i = 0; i < length; i++) {
      final c = sql[i];
      final next = (i + 1 < length) ? sql[i + 1] : '';

      // Xử lý chú thích dòng (-- ...)
      if (inLineComment) {
        if (c == '\n' || c == '\r') {
          inLineComment = false;
        }
        buffer.write(c);
        continue;
      }

      // Xử lý chú thích khối (/* ... */)
      if (inBlockComment) {
        if (c == '*' && next == '/') {
          inBlockComment = false;
          buffer.write('*/');
          i++;
          continue;
        }
        buffer.write(c);
        continue;
      }

      // Xử lý chuỗi nháy đơn ('...')
      if (inSingleQuote) {
        buffer.write(c);
        if (c == "'") {
          if (next == "'") {
            buffer.write("'");
            i++; // escape nháy kép ''
          } else {
            inSingleQuote = false;
          }
        }
        continue;
      }

      // Xử lý định danh nháy kép ("...")
      if (inDoubleQuote) {
        buffer.write(c);
        if (c == '"') {
          inDoubleQuote = false;
        }
        continue;
      }

      // Bắt đầu chú thích dòng
      if (c == '-' && next == '-') {
        inLineComment = true;
        buffer.write('--');
        i++;
        continue;
      }

      // Bắt đầu chú thích khối
      if (c == '/' && next == '*') {
        inBlockComment = true;
        buffer.write('/*');
        i++;
        continue;
      }

      // Bắt đầu chuỗi nháy đơn hoặc kép
      if (c == "'") {
        inSingleQuote = true;
        buffer.write(c);
        continue;
      }
      if (c == '"') {
        inDoubleQuote = true;
        buffer.write(c);
        continue;
      }

      // Nhận diện khối BEGIN / CASE ... END bên trong Trigger và biểu thức
      final isWordBoundaryBefore =
          (i == 0 || !RegExp(r'[a-zA-Z0-9_]').hasMatch(sql[i - 1]));
      if (isWordBoundaryBefore) {
        final upperRemaining = sql.substring(i).toUpperCase();
        if ((upperRemaining.startsWith('BEGIN') &&
                (i + 5 >= length ||
                    !RegExp(r'[a-zA-Z0-9_]').hasMatch(sql[i + 5]))) ||
            (upperRemaining.startsWith('CASE') &&
                (i + 4 >= length ||
                    !RegExp(r'[a-zA-Z0-9_]').hasMatch(sql[i + 4])))) {
          blockDepth++;
        } else if (upperRemaining.startsWith('END') &&
            (i + 3 >= length ||
                !RegExp(r'[a-zA-Z0-9_]').hasMatch(sql[i + 3]))) {
          if (blockDepth > 0) blockDepth--;
        }
      }

      if (c == ';' && blockDepth == 0) {
        final stmt = buffer.toString().trim();
        if (stmt.isNotEmpty) {
          statements.add(stmt);
        }
        buffer.clear();
      } else {
        buffer.write(c);
      }
    }

    final remaining = buffer.toString().trim();
    if (remaining.isNotEmpty) {
      statements.add(remaining);
    }

    return statements;
  }

  /// Đóng kết nối cơ sở dữ liệu
  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }

  /// Xóa file cơ sở dữ liệu cục bộ (phục vụ reset/logout)
  Future<void> deleteDatabaseFile() async {
    await close();
    final effectiveFactory = _customFactory ?? databaseFactory;
    final dbFolder = await effectiveFactory.getDatabasesPath();
    final path = join(dbFolder, 'meditwin_local.db');
    await effectiveFactory.deleteDatabase(path);
  }
}
