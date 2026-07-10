import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/message.dart';

/// Common country codes for the prefix dropdown.
const _countryCodes = [
  ('🇮🇩', '+62', 'Indonesia'),
  ('🇺🇸', '+1', 'US / Canada'),
  ('🇬🇧', '+44', 'UK'),
  ('🇦🇺', '+61', 'Australia'),
  ('🇩🇪', '+49', 'Germany'),
  ('🇫🇷', '+33', 'France'),
  ('🇳🇱', '+31', 'Netherlands'),
  ('🇯🇵', '+81', 'Japan'),
  ('🇰🇷', '+82', 'South Korea'),
  ('🇨🇳', '+86', 'China'),
  ('🇸🇬', '+65', 'Singapore'),
  ('🇲🇾', '+60', 'Malaysia'),
  ('🇵🇭', '+63', 'Philippines'),
  ('🇹🇭', '+66', 'Thailand'),
  ('🇻🇳', '+84', 'Vietnam'),
  ('🇮🇳', '+91', 'India'),
  ('🇷🇺', '+7', 'Russia'),
  ('🇧🇷', '+55', 'Brazil'),
  ('🇲🇽', '+52', 'Mexico'),
  ('🇿🇦', '+27', 'South Africa'),
];

/// Opens a modern modal bottom sheet to share a message via WhatsApp.
Future<void> openShareNumberModal(BuildContext context, Message message) async {
  final phoneController = TextEditingController();
  String selectedCode = '+62';

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder:
        (context) => StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              // Keep content above the keyboard.
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Share to Number",
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '"${message.title}" will be shared via WhatsApp.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 20),

                    // Country prefix + phone number
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Prefix dropdown
                        SizedBox(
                          width: 130,
                          child: DropdownButtonFormField<String>(
                            value: selectedCode,
                            decoration: const InputDecoration(
                              labelText: "Code",
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 12,
                              ),
                            ),
                            items:
                                _countryCodes.map((c) {
                                  return DropdownMenuItem(
                                    value: c.$2,
                                    child: Text(
                                      '${c.$1} ${c.$2}',
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  );
                                }).toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setSheetState(() => selectedCode = v);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Phone number input
                        Expanded(
                          child: TextField(
                            controller: phoneController,
                            autofocus: true,
                            decoration: const InputDecoration(
                              labelText: "Phone number",
                              hintText: "812 3456 7890",
                              prefixIcon: Icon(Icons.phone_outlined),
                            ),
                            keyboardType: TextInputType.phone,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Select from contacts
                    // SizedBox(
                    //   width: double.infinity,
                    //   child: FilledButton.tonalIcon(
                    //     onPressed:
                    //         () => _handleContactsButton(context, setSheetState),
                    //     icon: const Icon(Icons.contacts_outlined, size: 20),
                    //     label: const Text("Select from contacts"),
                    //   ),
                    // ),
                    // const SizedBox(height: 24),

                    // Actions
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text("Cancel"),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ValueListenableBuilder<TextEditingValue>(
                            valueListenable: phoneController,
                            builder: (context, value, _) {
                              final canShare = value.text.trim().isNotEmpty;
                              return FilledButton.icon(
                                onPressed:
                                    !canShare
                                        ? null
                                        : () async {
                                          final fullPhone =
                                              '$selectedCode${phoneController.text.trim()}';
                                          final encoded = Uri.encodeComponent(
                                            message.body,
                                          );
                                          final uri = Uri.parse(
                                            'https://wa.me/$fullPhone?text=$encoded',
                                          );
                                          try {
                                            await launchUrl(
                                              uri,
                                              mode:
                                                  LaunchMode
                                                      .externalApplication,
                                            );
                                          } catch (_) {
                                            // WhatsApp not installed or URL invalid.
                                          }
                                          if (context.mounted) {
                                            Navigator.pop(context);
                                          }
                                        },
                                icon: const Icon(Icons.send_rounded, size: 18),
                                label: const Text("Send"),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
  );
}

/// Handles the contact button tap – requests permission or shows settings prompt.
Future<void> _handleContactsButton(
  BuildContext dialogContext,
  void Function(void Function()) setSheetState,
) async {
  // ── 1. Try to request contacts permission ─────────────────────────────
  bool permissionGranted = false;
  bool permissionPermanentlyDenied = false;

  try {
    if (Platform.isAndroid) {
      // On Android we'd use a permission handler. Since we don't have a
      // permission package, we simulate the flow for now.
      // TODO: Integrate with permission_handler or flutter_contacts.
      permissionPermanentlyDenied = true;
    } else if (Platform.isIOS) {
      // On iOS we'd request CNContactStore access.
      // TODO: Integrate with permission_handler or flutter_contacts.
      permissionPermanentlyDenied = true;
    } else {
      // Desktop: show placeholder.
      permissionPermanentlyDenied = true;
    }
  } catch (_) {
    permissionPermanentlyDenied = true;
  }

  // ── 2. If permanently denied → show settings bottom sheet ────────────
  if (permissionPermanentlyDenied) {
    // Dismiss the permission-denied snackbar if any.
    ScaffoldMessenger.of(dialogContext).hideCurrentSnackBar();

    await showModalBottomSheet(
      context: dialogContext,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle (already shown by bottom sheet theme)
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.contacts_outlined, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Contact permission",
                      style: Theme.of(ctx).textTheme.titleMedium,
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      await launchUrl(
                        Uri.parse('app-settings:'),
                        mode: LaunchMode.externalApplication,
                      );
                    },
                    child: const Text("Settings"),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
    return;
  }

  // ── 3. Permission granted → open contact picker (placeholder) ────────
  if (permissionGranted) {
    // TODO: Use flutter_contacts to query and pick a contact.
    showDialog(
      context: dialogContext,
      builder:
          (ctx) => AlertDialog(
            title: const Text("Select contact"),
            content: const Text("Contact picker coming soon."),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("OK"),
              ),
            ],
          ),
    );
  }
}
