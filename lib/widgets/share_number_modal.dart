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
                                            // WhatsApp not installed.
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