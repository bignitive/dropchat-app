import '../../services/phone_normalizer.dart';

/// Where a number's label came from. A manual label always outranks a synced
/// one, so a contacts refresh never overwrites what the user typed.
enum LabelSource {
  none,
  manual,
  contact;

  static LabelSource parse(String? raw) => switch (raw) {
    'manual' => LabelSource.manual,
    'contact' => LabelSource.contact,
    _ => LabelSource.none,
  };
}

/// A phone number the user has sent to, stored canonically.
class PhoneNumber {
  final int? id;

  /// Canonical `+62812…` form. Unique across the table.
  final String e164;
  final String countryCode;
  final String nationalNumber;

  final String? label;
  final LabelSource labelSource;

  final String? contactId;
  final String? contactDisplayName;
  final DateTime? contactSyncedAt;

  /// True once we have written this number into the device address book.
  final bool savedToContacts;

  final DateTime createdAt;
  final DateTime updatedAt;

  const PhoneNumber({
    this.id,
    required this.e164,
    required this.countryCode,
    required this.nationalNumber,
    this.label,
    this.labelSource = LabelSource.none,
    this.contactId,
    this.contactDisplayName,
    this.contactSyncedAt,
    this.savedToContacts = false,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get hasLabel => label != null && label!.trim().isNotEmpty;
  bool get isLinkedToContact => contactId != null;

  /// Formatted number, e.g. `+62 812 3456 7890`.
  String get prettyNumber => PhoneNormalizer.pretty(e164);

  /// What to show as the primary line for this number.
  String get displayName => hasLabel ? label!.trim() : prettyNumber;

  factory PhoneNumber.fromMap(Map<String, Object?> map) => PhoneNumber(
    id: map['id'] as int?,
    e164: map['e164'] as String,
    countryCode: map['country_code'] as String,
    nationalNumber: map['national_number'] as String,
    label: map['label'] as String?,
    labelSource: LabelSource.parse(map['label_source'] as String?),
    contactId: map['contact_id'] as String?,
    contactDisplayName: map['contact_display_name'] as String?,
    contactSyncedAt: switch (map['contact_synced_at']) {
      final String s => DateTime.tryParse(s),
      _ => null,
    },
    savedToContacts: (map['saved_to_contacts'] as int? ?? 0) != 0,
    createdAt: DateTime.parse(map['created_at'] as String),
    updatedAt: DateTime.parse(map['updated_at'] as String),
  );

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'e164': e164,
    'country_code': countryCode,
    'national_number': nationalNumber,
    'label': label,
    'label_source': labelSource.name,
    'contact_id': contactId,
    'contact_display_name': contactDisplayName,
    'contact_synced_at': contactSyncedAt?.toIso8601String(),
    'saved_to_contacts': savedToContacts ? 1 : 0,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };
}

/// A number plus its aggregated send statistics, as shown in the Numbers tab.
class NumberWithStats {
  final PhoneNumber number;
  final int sendCount;
  final DateTime? lastSentAt;

  const NumberWithStats({
    required this.number,
    required this.sendCount,
    this.lastSentAt,
  });

  factory NumberWithStats.fromMap(Map<String, Object?> map) => NumberWithStats(
    number: PhoneNumber.fromMap(map),
    sendCount: (map['send_count'] as int?) ?? 0,
    lastSentAt: switch (map['last_sent_at']) {
      final String s => DateTime.tryParse(s),
      _ => null,
    },
  );
}
