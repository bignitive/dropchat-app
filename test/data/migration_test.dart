import 'dart:io';

import 'package:dropchat/data/migrations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Guards the one change in this overhaul that can destroy user data:
/// upgrading an installed v1 database to v2.
void main() {
  late Directory tempDir;
  late String dbPath;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('dropchat_migration');
    dbPath = p.join(tempDir.path, 'messages.db');
  });

  tearDown(() async {
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  /// Creates a database at the pre-overhaul schema and seeds it, exactly as a
  /// user upgrading from the released version would have on disk.
  Future<void> seedV1() async {
    final db = await databaseFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) => Migrations.createV1(db),
      ),
    );
    final now = DateTime.now().toIso8601String();
    await db.insert('messages', {
      'title': 'Order confirmation',
      'body': 'Hi, your *order* is ready.',
      'created_at': now,
      'updated_at': now,
    });
    await db.insert('messages', {
      'title': 'Reminder',
      'body': 'Don\'t forget tomorrow.',
      'created_at': now,
      'updated_at': now,
    });
    await db.close();
  }

  /// Reopens at v2 through the same upgrade path the app uses.
  Future<Database> openV2() => databaseFactory.openDatabase(
    dbPath,
    options: OpenDatabaseOptions(
      version: 2,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, _) async {
        await Migrations.createV1(db);
        await Migrations.v1ToV2(db);
      },
      onUpgrade: (db, from, to) async {
        if (from < 2) await Migrations.v1ToV2(db);
      },
    ),
  );

  test('upgrading from v1 preserves every existing message', () async {
    await seedV1();
    final db = await openV2();
    addTearDown(db.close);

    final rows = await db.query('messages', orderBy: 'id');
    expect(rows, hasLength(2));
    expect(rows[0]['title'], 'Order confirmation');
    expect(rows[0]['body'], 'Hi, your *order* is ready.');
    expect(rows[1]['title'], 'Reminder');

    // New columns exist and are backfilled with sane defaults.
    expect(rows[0]['last_number_id'], isNull);
    expect(rows[0]['send_count'], 0);
    expect(rows[0]['last_sent_at'], isNull);
    expect(await db.getVersion(), 2);
  });

  test('upgrade creates the numbers and send_history tables', () async {
    await seedV1();
    final db = await openV2();
    addTearDown(db.close);

    final tables = (await db.query(
      'sqlite_master',
      columns: ['name'],
      where: 'type = ?',
      whereArgs: ['table'],
    )).map((r) => r['name']).toSet();

    expect(tables, containsAll(['messages', 'numbers', 'send_history']));
  });

  test('a fresh install ends up with the same schema as an upgrade', () async {
    // Upgraded database.
    await seedV1();
    final upgraded = await openV2();
    final upgradedCols = await _columnNames(upgraded, 'messages');
    await upgraded.close();

    // Fresh database, onCreate path.
    final freshPath = p.join(tempDir.path, 'fresh.db');
    final fresh = await databaseFactory.openDatabase(
      freshPath,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, _) async {
          await Migrations.createV1(db);
          await Migrations.v1ToV2(db);
        },
      ),
    );
    addTearDown(fresh.close);

    expect(await _columnNames(fresh, 'messages'), upgradedCols);
  });

  test('foreign keys are enforced, so send history cascades', () async {
    await seedV1();
    final db = await openV2();
    addTearDown(db.close);

    final enabled = await db.rawQuery('PRAGMA foreign_keys');
    expect(enabled.first.values.first, 1, reason: 'PRAGMA foreign_keys is off');

    final now = DateTime.now().toIso8601String();
    final numberId = await db.insert('numbers', {
      'e164': '+628123456789',
      'country_code': '+62',
      'national_number': '8123456789',
      'created_at': now,
      'updated_at': now,
    });
    await db.insert('send_history', {
      'message_id': 1,
      'number_id': numberId,
      'body_snapshot': 'sent text',
      'status': 'launched',
      'sent_at': now,
    });

    await db.delete('messages', where: 'id = ?', whereArgs: [1]);
    expect(
      await db.query('send_history'),
      isEmpty,
      reason: 'deleting a message should cascade to its send history',
    );
  });

  test('deleting a number keeps its messages and clears last_number_id', () async {
    await seedV1();
    final db = await openV2();
    addTearDown(db.close);

    final now = DateTime.now().toIso8601String();
    final numberId = await db.insert('numbers', {
      'e164': '+628123456789',
      'country_code': '+62',
      'national_number': '8123456789',
      'created_at': now,
      'updated_at': now,
    });
    await db.update(
      'messages',
      {'last_number_id': numberId, 'send_count': 1, 'last_sent_at': now},
      where: 'id = ?',
      whereArgs: [1],
    );

    await db.delete('numbers', where: 'id = ?', whereArgs: [numberId]);

    final rows = await db.query('messages', where: 'id = ?', whereArgs: [1]);
    expect(rows, hasLength(1), reason: 'the message must survive');
    expect(rows.first['last_number_id'], isNull, reason: 'ON DELETE SET NULL');
    // The send counter is history, not a live reference — it stays put.
    expect(rows.first['send_count'], 1);
  });

  test('the unique index rejects a duplicate e164', () async {
    await seedV1();
    final db = await openV2();
    addTearDown(db.close);

    final now = DateTime.now().toIso8601String();
    Map<String, Object?> row() => {
      'e164': '+628123456789',
      'country_code': '+62',
      'national_number': '8123456789',
      'created_at': now,
      'updated_at': now,
    };

    await db.insert('numbers', row());
    expect(
      () => db.insert('numbers', row()),
      throwsA(isA<DatabaseException>()),
    );
  });
}

Future<List<String>> _columnNames(Database db, String table) async {
  final info = await db.rawQuery('PRAGMA table_info($table)');
  return info.map((r) => r['name'] as String).toList()..sort();
}
