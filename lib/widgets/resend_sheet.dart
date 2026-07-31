import 'package:flutter/material.dart';

import '../data/models/phone_number.dart';
import '../l10n/generated/app_localizations.dart';

/// What the user chose in the resend sheet.
enum ResendChoice { lastNumber, differentNumber }

/// Offers the number this message last went to, or a fresh one.
///
/// Callers skip this entirely when the message has never been sent — there is
/// no "same number" to offer, so the editor's picker opens directly.
Future<ResendChoice?> showResendSheet(
  BuildContext context, {
  required PhoneNumber lastNumber,
}) {
  final l10n = AppL10n.of(context);

  return showModalBottomSheet<ResendChoice>(
    context: context,
    useSafeArea: true,
    builder:
        (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  l10n.resendTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.send_rounded),
                title: Text(l10n.resendToLast(lastNumber.displayName)),
                // Always show the actual number: when the label is a contact
                // name, "Send to Mum" alone is not enough to confirm it is
                // going to the right place.
                subtitle: Text(lastNumber.prettyNumber),
                onTap: () => Navigator.pop(context, ResendChoice.lastNumber),
              ),
              ListTile(
                leading: const Icon(Icons.dialpad_rounded),
                title: Text(l10n.resendToNew),
                onTap:
                    () => Navigator.pop(context, ResendChoice.differentNumber),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
  );
}
