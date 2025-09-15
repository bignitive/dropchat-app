import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../models/message.dart';

Future<void> openShareNumberModal(BuildContext context, Message message) async {
  final phoneController = TextEditingController();

  await showDialog(
    context: context,
    builder:
        (context) => AlertDialog(
          title: const Text("Share to Number"),
          content: TextField(
            controller: phoneController,
            decoration: const InputDecoration(labelText: "Phone number"),
            keyboardType: TextInputType.phone,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                final phone = phoneController.text.trim();
                if (phone.isNotEmpty) {
                  final text =
                      "To: $phone\n\n${message.title}\n${message.body}";
                  Share.share(text);
                }
                Navigator.pop(context);
              },
              child: const Text("Share"),
            ),
          ],
        ),
  );
}
