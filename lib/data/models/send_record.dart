/// One attempt to hand a message off to WhatsApp.
///
/// [SendStatus.launched] is the honest maximum this app can observe: WhatsApp
/// only prefills its composer, and the user still taps send there. There is no
/// callback telling us whether they did.
enum SendStatus {
  launched,
  failed;

  static SendStatus parse(String? raw) =>
      raw == 'failed' ? SendStatus.failed : SendStatus.launched;
}

class SendRecord {
  final int? id;
  final int messageId;
  final int numberId;

  /// The body exactly as handed to WhatsApp. The message may be edited later.
  final String bodySnapshot;

  final SendStatus status;
  final DateTime sentAt;

  const SendRecord({
    this.id,
    required this.messageId,
    required this.numberId,
    required this.bodySnapshot,
    this.status = SendStatus.launched,
    required this.sentAt,
  });

  factory SendRecord.fromMap(Map<String, Object?> map) => SendRecord(
    id: map['id'] as int?,
    messageId: map['message_id'] as int,
    numberId: map['number_id'] as int,
    bodySnapshot: map['body_snapshot'] as String? ?? '',
    status: SendStatus.parse(map['status'] as String?),
    sentAt: DateTime.parse(map['sent_at'] as String),
  );

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'message_id': messageId,
    'number_id': numberId,
    'body_snapshot': bodySnapshot,
    'status': status.name,
    'sent_at': sentAt.toIso8601String(),
  };
}
