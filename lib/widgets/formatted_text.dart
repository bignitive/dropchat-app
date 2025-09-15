import 'package:flutter/material.dart';

class FormattedText extends StatelessWidget {
  final String text;
  final TextStyle? style;

  const FormattedText(this.text, {super.key, this.style});

  @override
  Widget build(BuildContext context) {
    final spans = _parseText(
      text,
      style ?? Theme.of(context).textTheme.bodyMedium!,
    );
    return RichText(text: TextSpan(children: spans));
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
