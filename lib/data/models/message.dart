/// A saved message template.
///
/// Timestamps are stored as ISO-8601 strings, matching the v1 schema.
class Message {
  final int? id;
  final String title;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// The number this message was most recently sent to, or null if it has
  /// never been sent. Drives the "resend to same number" shortcut.
  final int? lastNumberId;

  final int sendCount;
  final DateTime? lastSentAt;

  const Message({
    this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
    this.lastNumberId,
    this.sendCount = 0,
    this.lastSentAt,
  });

  bool get hasBeenSent => lastNumberId != null;

  factory Message.fromMap(Map<String, Object?> map) {
    return Message(
      id: map['id'] as int?,
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      lastNumberId: map['last_number_id'] as int?,
      sendCount: (map['send_count'] as int?) ?? 0,
      lastSentAt: switch (map['last_sent_at']) {
        final String s => DateTime.tryParse(s),
        _ => null,
      },
    );
  }

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'title': title,
    'body': body,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'last_number_id': lastNumberId,
    'send_count': sendCount,
    'last_sent_at': lastSentAt?.toIso8601String(),
  };
}

/// A message joined with the details of one particular send.
///
/// Powers the number detail page, where [bodySnapshot] — not [Message.body] —
/// is what that number actually received.
class SentMessage {
  final Message message;
  final String bodySnapshot;
  final DateTime sentAt;
  final String status;

  const SentMessage({
    required this.message,
    required this.bodySnapshot,
    required this.sentAt,
    required this.status,
  });

  bool get failed => status == 'failed';

  /// True when the message has been edited since this send, so the saved text
  /// no longer matches what was delivered.
  bool get isStale => bodySnapshot != message.body;

  factory SentMessage.fromMap(Map<String, Object?> map) => SentMessage(
    message: Message.fromMap(map),
    bodySnapshot: map['body_snapshot'] as String? ?? '',
    sentAt: DateTime.parse(map['sent_at'] as String),
    status: map['status'] as String? ?? 'launched',
  );
}
