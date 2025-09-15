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
          title: Text(message == null ? "Create Message" : "Edit Message"),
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
              Text("Preview:", style: Theme.of(context).textTheme.bodySmall),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: FormattedText(
                  bodyController.text,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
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
