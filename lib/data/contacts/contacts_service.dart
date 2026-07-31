import 'package:flutter_contacts/flutter_contacts.dart';

import '../../services/phone_normalizer.dart';
import '../models/phone_number.dart';
import '../repositories/number_repository.dart';

enum PermissionOutcome { granted, denied, permanentlyDenied }

final contactsService = ContactsService();

/// Two-way bridge between saved numbers and the device address book.
///
/// Everything here is opt-in and just-in-time: permission is never requested
/// at startup, only when the user asks for a sync or a save. Contact data is
/// read into labels on-device and never leaves it.
class ContactsService {
  /// Properties we actually need. Requesting only these keeps the read cheap
  /// and avoids pulling photos for every contact on the device.
  static const _neededProperties = {
    ContactProperty.name,
    ContactProperty.phone,
  };

  Future<PermissionOutcome> ensureReadPermission() =>
      _request(PermissionType.read);

  /// Android grants contacts read and write together, but asking for
  /// [PermissionType.readWrite] makes the intent explicit and is correct on
  /// platforms that separate them.
  Future<PermissionOutcome> ensureWritePermission() =>
      _request(PermissionType.readWrite);

  Future<PermissionOutcome> _request(PermissionType type) async {
    final status = await FlutterContacts.permissions.request(type);
    return switch (status) {
      // `limited` means the user picked specific contacts (iOS 18+). That is
      // still a working grant, just a smaller address book.
      PermissionStatus.granted || PermissionStatus.limited =>
        PermissionOutcome.granted,
      PermissionStatus.permanentlyDenied || PermissionStatus.restricted =>
        PermissionOutcome.permanentlyDenied,
      _ => PermissionOutcome.denied,
    };
  }

  /// Opens system settings so a permanently-denied permission can be granted.
  Future<void> openSettings() => FlutterContacts.permissions.openSettings();

  /// Fills in labels for saved numbers from the address book.
  ///
  /// Returns how many numbers changed. Numbers the user labelled by hand are
  /// skipped — a sync must never overwrite a manual choice.
  Future<int> refreshLabelsFromContacts() async {
    if (await ensureReadPermission() != PermissionOutcome.granted) return 0;

    final contacts = await FlutterContacts.getAll(
      properties: _neededProperties,
    );

    // Index every contact phone by its trailing digits, so a contact saved as
    // "0812…" still matches a number stored as "+62812…".
    final byKey = <String, Contact>{};
    for (final contact in contacts) {
      for (final phone in contact.phones) {
        // normalizedNumber is already E.164 on Android; fall back to whatever
        // the user typed elsewhere.
        final key = PhoneNormalizer.matchKey(
          phone.normalizedNumber ?? phone.number,
        );
        if (key.isNotEmpty) byKey.putIfAbsent(key, () => contact);
      }
    }

    var updated = 0;
    for (final entry in await numberRepo.all()) {
      final number = entry.number;
      if (number.labelSource == LabelSource.manual) continue;

      final match = byKey[PhoneNormalizer.matchKey(number.e164)];

      if (match == null) {
        // Previously linked, but that contact is gone: drop the stale label
        // rather than showing a name that no longer exists.
        if (number.isLinkedToContact) {
          await numberRepo.unlinkContact(number.id!);
          updated++;
        }
        continue;
      }

      final name = _displayNameOf(match);
      final contactId = match.id;
      if (name == null || contactId == null) continue;
      if (number.contactId == contactId && number.label == name) continue;

      await numberRepo.linkContact(
        number.id!,
        contactId: contactId,
        displayName: name,
      );
      updated++;
    }

    return updated;
  }

  /// Writes a saved number into the address book as a new contact.
  Future<bool> saveToContacts(PhoneNumber number, String displayName) async {
    if (await ensureWritePermission() != PermissionOutcome.granted) {
      return false;
    }

    final name = displayName.trim();
    if (name.isEmpty || number.id == null) return false;

    try {
      final contactId = await FlutterContacts.create(
        Contact(
          name: Name(first: name),
          phones: [Phone(number: number.e164)],
        ),
      );

      await numberRepo.markSavedToContacts(number.id!, true);
      await numberRepo.linkContact(
        number.id!,
        contactId: contactId,
        displayName: name,
      );
      return true;
    } catch (_) {
      // Writing can fail for reasons outside our control (no writable
      // account configured, vendor ROM restrictions). Report it so the caller
      // can tell the user rather than silently appearing to succeed.
      return false;
    }
  }

  /// The platform-computed display name, falling back to the structured name
  /// when the platform did not provide one.
  String? _displayNameOf(Contact contact) {
    final display = contact.displayName?.trim();
    if (display != null && display.isNotEmpty) return display;

    final name = contact.name;
    if (name == null) return null;
    final joined = [
      name.first,
      name.last,
    ].where((p) => p != null && p.trim().isNotEmpty).join(' ').trim();
    return joined.isEmpty ? null : joined;
  }
}
