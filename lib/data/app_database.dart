import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'migrations.dart';

/// Single sqflite connection for the app.
class AppDatabase {
  AppDatabase._();

  static const int version = 2;
  static const String fileName = 'messages.db';

  static Database? _db;
  static Future<Database>? _opening;

  /// Returns the shared database, opening it on first use.
  ///
  /// The in-flight future is cached as well as the result, so concurrent
  /// callers during startup share one `openDatabase` rather than racing.
  static Future<Database> instance() {
    final db = _db;
    if (db != null) return Future.value(db);
    return _opening ??= _open();
  }

  static Future<Database> _open() async {
    final db = await openDatabase(
      join(await getDatabasesPath(), fileName),
      version: version,
      // Must be onConfigure, not onOpen: sqflite leaves foreign keys off by
      // default, and enforcement cannot be toggled inside a transaction.
      // Without this every ON DELETE CASCADE/SET NULL silently does nothing.
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, _) async {
        await Migrations.createV1(db);
        await Migrations.v1ToV2(db);
      },
      onUpgrade: (db, from, to) async {
        if (from < 2) await Migrations.v1ToV2(db);
      },
    );
    _db = db;
    _opening = null;
    return db;
  }

  /// Closes and forgets the connection so a test can reopen from disk.
  @visibleForTesting
  static Future<void> resetForTest() async {
    await _db?.close();
    _db = null;
    _opening = null;
  }
}
