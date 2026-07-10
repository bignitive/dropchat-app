import 'dart:io';
import 'package:flutter/material.dart';

/// Returns the default system font family per platform
/// (null → platform default: Roboto on Android, SF Pro on iOS).
String? _messageFontFamily() {
  if (Platform.isAndroid) return null; // Roboto
  if (Platform.isIOS) return null; // San Francisco
  return null;
}

/// Returns a copy of [style] with the platform-specific message font applied.
TextStyle _messageStyle(TextStyle style) {
  return style.copyWith(fontFamily: _messageFontFamily());
}

class FormattedText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  const FormattedText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final base = _messageStyle(style ?? Theme.of(context).textTheme.bodyMedium!);
    final spans = _parseText(text, base);
    return RichText(
      text: TextSpan(children: spans),
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.clip,
    );
  }

  List<TextSpan> _parseText(String input, TextStyle baseStyle) {
    final spans = <TextSpan>[];

    final regex = RegExp(r'(\*[^*]+\*|_[^_]+_|~[^~]+~|`[^`]+`)');

    int start = 0;

    for (final match in regex.allMatches(input)) {
      if (match.start > start) {
        spans.add(
          TextSpan(text: input.substring(start, match.start), style: baseStyle),
        );
      }

      final matchText = match.group(0)!;
      TextStyle formattedStyle = baseStyle;

      if (matchText.startsWith('*')) {
        formattedStyle = baseStyle.copyWith(fontWeight: FontWeight.bold);
      } else if (matchText.startsWith('_')) {
        formattedStyle = baseStyle.copyWith(fontStyle: FontStyle.italic);
      } else if (matchText.startsWith('~')) {
        formattedStyle = baseStyle.copyWith(
          decoration: TextDecoration.lineThrough,
        );
      } else if (matchText.startsWith('`')) {
        formattedStyle = baseStyle.copyWith(fontFamily: 'monospace');
      }

      spans.add(
        TextSpan(
          text: matchText.substring(1, matchText.length - 1),
          style: formattedStyle,
        ),
      );

      start = match.end;
    }

    if (start < input.length) {
      spans.add(TextSpan(text: input.substring(start), style: baseStyle));
    }

    return spans;
  }
}