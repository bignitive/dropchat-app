import 'package:sqflite/sqflite.dart';

import '../app_database.dart';
import '../models/send_record.dart';

final sendRepo = SendRepository();

class SendRepository {
  Future<Database> get _db => AppDatabase.instance();

  Future<int> record({
    required int messageId,
    required int numberId,
    required String bodySnapshot,
    SendStatus status = SendStatus.launched,
    DatabaseExecutor? txn,
  }) async {
    final db = txn ?? await _db;
    return db.insert('send_history', {
      'message_id': messageId,
      'number_id': numberId,
      'body_snapshot': bodySnapshot,
      'status': status.name,
      'sent_at': DateTime.now().toIso8601String(),
    });
  }

  /// Downgrades a record to `failed` once we learn the handoff didn't work.
  /// The row is written before launching, so this is always an update.
  Future<void> markStatus(int sendId, SendStatus status) async {
    final db = await _db;
    await db.update(
      'send_history',
      {'status': status.name},
      where: 'id = ?',
      whereArgs: [sendId],
    );
  }

  Future<List<SendRecord>> forNumber(int numberId) async {
    final db = await _db;
    final rows = await db.query(
      'send_history',
      where: 'number_id = ?',
      whereArgs: [numberId],
      orderBy: 'sent_at DESC',
    );
    return rows.map(SendRecord.fromMap).toList();
  }
}
