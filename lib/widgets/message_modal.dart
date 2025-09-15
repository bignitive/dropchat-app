import 'package:flutter/material.dart';
import '../db.dart';
import '../models/message.dart';
import './formatted_text.dart';

Future<void> openMessageModal(
  BuildContext context, {
  Message? message,
  required VoidCallback onSaved,
}) async {
  final titleController = TextEditingController(text: message?.title ?? '');
  final bodyController = TextEditingController(text: message?.body ?? '');

  await showDialog(
    context: context,
    builder:
        (context) => AlertDialog(
          title: Text(message == null ? "Create Chat" : "Edit Chat"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: "Title"),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: bodyController,
                decoration: const InputDecoration(labelText: "Body"),
                maxLines: 3,
              ),
              const SizedBox(height: 8),
              Text("Preview:", style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 4),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: bodyController,
                builder: (context, value, _) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50, // subtle background
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.grey.shade300, // light, neutral border
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02), // soft depth
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      value.text,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 14,
                        height: 1.5,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            FilledButton(
              onPressed: () async {
                final db = await AppDatabase.instance();
                final now = DateTime.now().toIso8601String();

                if (message == null) {
                  await db.insert('messages', {
                    'title': titleController.text,
                    'body': bodyController.text,
                    'created_at': now,
                    'updated_at': now,
                  });
                } else {
                  await db.update(
                    'messages',
                    {
                      'title': titleController.text,
                      'body': bodyController.text,
                      'updated_at': now,
                    },
                    where: 'id = ?',
                    whereArgs: [message.id],
                  );
                }
                onSaved();
                Navigator.pop(context);
              },
              child: const Text("Save"),
            ),
          ],
        ),
  );
}
