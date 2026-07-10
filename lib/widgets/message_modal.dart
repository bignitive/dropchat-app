import 'package:flutter/material.dart';
import '../db.dart';
import '../models/message.dart';
import 'formatted_text.dart';
import 'share_number_modal.dart';

/// Opens a modern modal bottom sheet to create or edit a chat message.
/// After saving, opens the share dialog for the saved message.
Future<void> openMessageModal(
  BuildContext context, {
  Message? message,
  required VoidCallback onSaved,
}) async {
  final titleController = TextEditingController(text: message?.title ?? '');
  final bodyController = TextEditingController(text: message?.body ?? '');

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder:
        (context) => Padding(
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
                  message == null ? "Create Chat" : "Edit Chat",
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 20),

                TextField(
                  controller: titleController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: "Title",
                    hintText: "e.g. Order confirmation",
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: bodyController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: "Message",
                    hintText: "Write your message…",
                    alignLabelWithHint: true,
                  ),
                  minLines: 3,
                  maxLines: 6,
                ),
                const SizedBox(height: 20),

                Text(
                  "Preview",
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 8),

                // Live preview styled as a chat bubble.
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: bodyController,
                  builder: (context, value, _) {
                    final colorScheme = Theme.of(context).colorScheme;
                    return Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 120),
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 14,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer.withValues(
                            alpha: 0.5,
                          ),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(4),
                            topRight: Radius.circular(16),
                            bottomLeft: Radius.circular(16),
                            bottomRight: Radius.circular(16),
                          ),
                        ),
                        child: FormattedText(
                          value.text.isEmpty
                              ? "Your message will appear here"
                              : value.text,
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(
                            color:
                                value.text.isEmpty
                                    ? Colors.grey.shade500
                                    : const Color(0xFF111B21),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),

                // Actions.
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
                        valueListenable: titleController,
                        builder: (context, titleValue, _) {
                          final canSave = titleValue.text.trim().isNotEmpty;
                          return FilledButton.icon(
                            onPressed:
                                !canSave
                                    ? null
                                    : () async {
                                      final db = await AppDatabase.instance();
                                      final now =
                                          DateTime.now().toIso8601String();

                                      int? savedId;

                                      if (message == null) {
                                        savedId = await db.insert('messages', {
                                          'title': titleController.text.trim(),
                                          'body': bodyController.text,
                                          'created_at': now,
                                          'updated_at': now,
                                        });
                                      } else {
                                        await db.update(
                                          'messages',
                                          {
                                            'title':
                                                titleController.text.trim(),
                                            'body': bodyController.text,
                                            'updated_at': now,
                                          },
                                          where: 'id = ?',
                                          whereArgs: [message.id],
                                        );
                                        savedId = message.id;
                                      }

                                      onSaved();

                                      // Build a Message object for sharing.
                                      final savedMessage = Message(
                                        id: savedId,
                                        title: titleController.text.trim(),
                                        body: bodyController.text,
                                        createdAt: now,
                                        updatedAt: now,
                                      );

                                      if (context.mounted) {
                                        Navigator.pop(context);
                                        // Open share dialog for this message.
                                        openShareNumberModal(
                                          context,
                                          savedMessage,
                                        );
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
        ),
  );
}
