import 'package:sqflite/sqflite.dart';

import '../app_database.dart';
import '../models/message.dart';

/// Shared instance. Matches the existing global-singleton convention used by
/// `themeManager`, rather than pulling in a DI package for three objects.
final messageRepo = MessageRepository();

class MessageRepository {
  Future<Database> get _db => AppDatabase.instance();

  Future<List<Message>> all({String orderBy = 'updated_at DESC'}) async {
    final db = await _db;
    final rows = await db.query('messages', orderBy: orderBy);
    return rows.map(Message.fromMap).toList();
  }

  Future<Message?> byId(int id) async {
    final db = await _db;
    final rows = await db.query(
      'messages',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Message.fromMap(rows.first);
  }

  /// Every send made to [numberId], newest first, each carrying the body as it
  /// was actually sent. One message appears once per send, not once overall.
  Future<List<SentMessage>> forNumber(int numberId) async {
    final db = await _db;
    final rows = await db.rawQuery(
      '''
      SELECT m.*, sh.body_snapshot, sh.sent_at, sh.status
      FROM send_history sh
      JOIN messages m ON m.id = sh.message_id
      WHERE sh.number_id = ?
      ORDER BY sh.sent_at DESC
      ''',
      [numberId],
    );
    return rows.map(SentMessage.fromMap).toList();
  }

  Future<int> create({
    required String title,
    required String body,
    DatabaseExecutor? txn,
  }) async {
    final db = txn ?? await _db;
    final now = DateTime.now().toIso8601String();
    return db.insert('messages', {
      'title': title,
      'body': body,
      'created_at': now,
      'updated_at': now,
      'send_count': 0,
    });
  }

  Future<void> update(
    int id, {
    String? title,
    String? body,
    DatabaseExecutor? txn,
  }) async {
    if (title == null && body == null) return;
    final db = txn ?? await _db;
    await db.update(
      'messages',
      {
        if (title != null) 'title': title,
        if (body != null) 'body': body,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> delete(int id) => deleteAll([id]);

  Future<void> deleteAll(Iterable<int> ids) async {
    final list = ids.toList();
    if (list.isEmpty) return;
    final db = await _db;
    final placeholders = List.filled(list.length, '?').join(', ');
    // send_history rows are removed by ON DELETE CASCADE, which only fires
    // because AppDatabase turns foreign keys on in onConfigure.
    await db.delete(
      'messages',
      where: 'id IN ($placeholders)',
      whereArgs: list,
    );
  }

  /// Records that this message went to [numberId], so the row can offer
  /// "resend to the same number" without a join.
  Future<void> markSent(
    int id, {
    required int numberId,
    required DateTime at,
    DatabaseExecutor? txn,
  }) async {
    final db = txn ?? await _db;
    await db.rawUpdate(
      '''
      UPDATE messages
      SET last_number_id = ?, last_sent_at = ?, send_count = send_count + 1,
          updated_at = ?
      WHERE id = ?
      ''',
      [numberId, at.toIso8601String(), at.toIso8601String(), id],
    );
  }
}
