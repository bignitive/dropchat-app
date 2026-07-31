import 'package:sqflite/sqflite.dart';

/// Schema definitions and upgrade steps for the app database.
///
/// Every schema change gets its own `vNtoVN1` method. [AppDatabase.onCreate]
/// runs [createV1] followed by every upgrade in order, so a fresh install and
/// an upgraded install converge on byte-identical schemas.
class Migrations {
  Migrations._();

  /// The original v1 schema, kept verbatim so fresh installs replay the exact
  /// history that existing installs went through.
  static Future<void> createV1(Database db) async {
    await db.execute('''
      CREATE TABLE messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  /// Adds number storage and send history.
  ///
  /// `messages` is only ALTERed — existing rows are preserved untouched, which
  /// is the entire point of this migration. `title` deliberately stays
  /// `NOT NULL`: SQLite cannot drop that constraint without a full table
  /// rebuild, and the editor always writes a non-empty title anyway.
  static Future<void> v1ToV2(Database db) async {
    await db.execute('''
      CREATE TABLE numbers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        e164 TEXT NOT NULL UNIQUE,
        country_code TEXT NOT NULL,
        national_number TEXT NOT NULL,
        label TEXT,
        label_source TEXT NOT NULL DEFAULT 'none',
        contact_id TEXT,
        contact_display_name TEXT,
        contact_synced_at TEXT,
        saved_to_contacts INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // body_snapshot records the text as actually sent. The message may be
    // edited afterwards, and a number's history must stay truthful about what
    // that number really received.
    await db.execute('''
      CREATE TABLE send_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        message_id INTEGER NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
        number_id INTEGER NOT NULL REFERENCES numbers(id) ON DELETE CASCADE,
        body_snapshot TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'launched',
        sent_at TEXT NOT NULL
      )
    ''');

    // ON DELETE SET NULL, not CASCADE: deleting a number must never delete the
    // messages that were sent to it.
    await db.execute(
      'ALTER TABLE messages ADD COLUMN last_number_id INTEGER '
      'REFERENCES numbers(id) ON DELETE SET NULL',
    );
    await db.execute(
      'ALTER TABLE messages ADD COLUMN send_count INTEGER NOT NULL DEFAULT 0',
    );
    await db.execute('ALTER TABLE messages ADD COLUMN last_sent_at TEXT');

    for (final sql in const [
      'CREATE INDEX IF NOT EXISTS idx_messages_updated_at ON messages(updated_at DESC)',
      'CREATE INDEX IF NOT EXISTS idx_numbers_updated_at ON numbers(updated_at DESC)',
      'CREATE INDEX IF NOT EXISTS idx_numbers_contact_id ON numbers(contact_id)',
      'CREATE INDEX IF NOT EXISTS idx_send_number_sent ON send_history(number_id, sent_at DESC)',
      'CREATE INDEX IF NOT EXISTS idx_send_message_sent ON send_history(message_id, sent_at DESC)',
    ]) {
      await db.execute(sql);
    }
  }
}
