import 'package:flutter/material.dart';

import '../theme.dart';
import 'formatted_text.dart';

/// Renders message text the way WhatsApp will, in an outgoing chat bubble.
///
/// This is the only place the user sees their `*markers*` resolved, so it is
/// what makes the format toolbar legible.
class ChatBubblePreview extends StatelessWidget {
  const ChatBubblePreview({
    super.key,
    required this.text,
    required this.placeholder,
  });

  final String text;

  /// Shown when [text] is empty.
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantics = context.semantics;
    final isEmpty = text.trim().isEmpty;

    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: const BoxConstraints(minWidth: 120),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
        decoration: BoxDecoration(
          color: semantics.bubbleBackground,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(4),
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(16),
          ),
        ),
        child: FormattedText(
          isEmpty ? placeholder : text,
          style: theme.textTheme.bodyMedium?.copyWith(
            color:
                isEmpty ? semantics.placeholderText : semantics.bubbleForeground,
          ),
        ),
      ),
    );
  }
}
