import 'package:sqflite/sqflite.dart';

import '../../services/phone_normalizer.dart';
import '../app_database.dart';
import '../models/phone_number.dart';

final numberRepo = NumberRepository();

class NumberRepository {
  Future<Database> get _db => AppDatabase.instance();

  /// All numbers with their send statistics — numbers that have been used
  /// recently first, never-used ones last.
  Future<List<NumberWithStats>> all() async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT n.*,
             COUNT(sh.id) AS send_count,
             MAX(sh.sent_at) AS last_sent_at
      FROM numbers n
      LEFT JOIN send_history sh ON sh.number_id = n.id
      GROUP BY n.id
      ORDER BY (last_sent_at IS NULL), last_sent_at DESC, n.updated_at DESC
    ''');
    return rows.map(NumberWithStats.fromMap).toList();
  }

  Future<PhoneNumber?> byId(int id) async {
    final db = await _db;
    final rows = await db.query(
      'numbers',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : PhoneNumber.fromMap(rows.first);
  }

  Future<PhoneNumber?> byE164(String e164, {DatabaseExecutor? txn}) async {
    final db = txn ?? await _db;
    final rows = await db.query(
      'numbers',
      where: 'e164 = ?',
      whereArgs: [e164],
      limit: 1,
    );
    return rows.isEmpty ? null : PhoneNumber.fromMap(rows.first);
  }

  /// Finds or creates the number for [countryCode] + [rawNational].
  ///
  /// Deliberately select-then-insert rather than `INSERT … RETURNING`:
  /// Android's bundled SQLite only supports RETURNING from API 30.
  ///
  /// Throws [ArgumentError] if the input cannot form a valid E.164 number;
  /// callers validate first via [PhoneNormalizer.toE164].
  Future<PhoneNumber> upsert({
    required String countryCode,
    required String rawNational,
    DatabaseExecutor? txn,
  }) async {
    final e164 = PhoneNormalizer.toE164(countryCode, rawNational);
    if (e164 == null) {
      throw ArgumentError.value(rawNational, 'rawNational', 'Not a valid number');
    }

    final db = txn ?? await _db;
    final existing = await byE164(e164, txn: db);
    final now = DateTime.now().toIso8601String();

    if (existing != null) {
      await db.update(
        'numbers',
        {'updated_at': now},
        where: 'id = ?',
        whereArgs: [existing.id],
      );
      return PhoneNumber.fromMap({...existing.toMap(), 'updated_at': now});
    }

    final national = PhoneNormalizer.nationalPart(countryCode, rawNational);
    final values = {
      'e164': e164,
      'country_code': '+${PhoneNormalizer.digitsOnly(countryCode)}',
      'national_number': national,
      'label_source': LabelSource.none.name,
      'saved_to_contacts': 0,
      'created_at': now,
      'updated_at': now,
    };
    final id = await db.insert('numbers', values);
    return PhoneNumber.fromMap({...values, 'id': id});
  }

  /// Sets a label. Pass null to clear it and reset the source to `none`.
  Future<void> setLabel(
    int id,
    String? label, {
    required LabelSource source,
  }) async {
    final db = await _db;
    final trimmed = label?.trim();
    final isEmpty = trimmed == null || trimmed.isEmpty;
    await db.update(
      'numbers',
      {
        'label': isEmpty ? null : trimmed,
        'label_source': isEmpty ? LabelSource.none.name : source.name,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Links a number to a device contact and adopts its name as the label —
  /// but only when the user has not set one manually.
  Future<void> linkContact(
    int id, {
    required String contactId,
    required String displayName,
  }) async {
    final db = await _db;
    final current = await byId(id);
    final keepManualLabel = current?.labelSource == LabelSource.manual;
    final now = DateTime.now().toIso8601String();

    await db.update(
      'numbers',
      {
        'contact_id': contactId,
        'contact_display_name': displayName,
        'contact_synced_at': now,
        if (!keepManualLabel) 'label': displayName,
        if (!keepManualLabel) 'label_source': LabelSource.contact.name,
        'updated_at': now,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Unlinks from the address book. A label that came from the contact is
  /// dropped with it; a manual label survives.
  Future<void> unlinkContact(int id) async {
    final db = await _db;
    final current = await byId(id);
    final dropLabel = current?.labelSource == LabelSource.contact;
    await db.update(
      'numbers',
      {
        'contact_id': null,
        'contact_display_name': null,
        'contact_synced_at': null,
        if (dropLabel) 'label': null,
        if (dropLabel) 'label_source': LabelSource.none.name,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> markSavedToContacts(int id, bool saved) async {
    final db = await _db;
    await db.update(
      'numbers',
      {
        'saved_to_contacts': saved ? 1 : 0,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Deletes a number. Its send history cascades away; messages survive with
  /// `last_number_id` set to NULL.
  Future<void> delete(int id) async {
    final db = await _db;
    await db.delete('numbers', where: 'id = ?', whereArgs: [id]);
  }
}
