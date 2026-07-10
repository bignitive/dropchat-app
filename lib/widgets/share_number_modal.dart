import 'dart:io';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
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

/// Opens a modern modal bottom sheet to share a message to a phone number.
Future<void> openShareNumberModal(
  BuildContext context,
  Message message,
) async {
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
                      '"${message.title}" will be shared to this number.',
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
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.tonalIcon(
                        onPressed: () {
                          // ──────────────────────────────────────────────
                          // TODO: Real contacts integration
                          // Requires devices permissions & a package like
                          // `flutter_contacts` or `contacts_service`.
                          // For now shows a placeholder dialog.
                          // ──────────────────────────────────────────────
                          if (Platform.isAndroid) {
                            // On Android you would request
                            // <uses-permission android:name="android.permission.READ_CONTACTS" />
                          } else if (Platform.isIOS) {
                            // On iOS add NSContactsUsageDescription to Info.plist
                          }

                          showDialog(
                            context: context,
                            builder:
                                (ctx) => AlertDialog(
                                  title: const Text("Select contact"),
                                  content: const Text(
                                    "Contacts integration requires native setup.\n\n"
                                    "To enable: add a contacts package like "
                                    "flutter_contacts, request runtime "
                                    "permission, and query the device contacts.",
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: const Text("OK"),
                                    ),
                                  ],
                                ),
                          );
                        },
                        icon: const Icon(Icons.contacts_outlined, size: 20),
                        label: const Text("Select from contacts"),
                      ),
                    ),
                    const SizedBox(height: 24),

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
                                        : () {
                                          final phone =
                                              '$selectedCode${phoneController.text.trim()}';
                                          final text =
                                              "To: $phone\n\n${message.title}\n${message.body}";
                                          Share.share(text);
                                          Navigator.pop(context);
                                        },
                                icon: const Icon(
                                  Icons.share_outlined,
                                  size: 18,
                                ),
                                label: const Text("Share"),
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