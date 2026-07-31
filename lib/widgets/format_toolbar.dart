import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';

/// The WhatsApp formatting markers, in toolbar order.
enum TextFormat {
  bold('*'),
  italic('_'),
  strikethrough('~'),
  monospace('`');

  const TextFormat(this.marker);

  /// The character WhatsApp wraps the span in.
  final String marker;
}

/// Result of toggling a marker around a selection.
class FormatResult {
  const FormatResult(this.text, this.selection);

  final String text;
  final TextSelection selection;
}

/// Wraps or unwraps [selection] in [format]'s marker.
///
/// Pure so it can be tested without pumping a widget. The returned selection
/// always covers the same visible text the user had highlighted, so they can
/// apply a second format immediately.
FormatResult applyMarker(
  String text,
  TextSelection selection,
  TextFormat format,
) {
  if (!selection.isValid || selection.isCollapsed) {
    return FormatResult(text, selection);
  }

  final marker = format.marker;
  final start = selection.start;
  final end = selection.end;
  final selected = text.substring(start, end);

  // Already wrapped inside the selection: *word* -> word
  if (selected.length >= marker.length * 2 &&
      selected.startsWith(marker) &&
      selected.endsWith(marker)) {
    final inner = selected.substring(
      marker.length,
      selected.length - marker.length,
    );
    return FormatResult(
      text.replaceRange(start, end, inner),
      TextSelection(baseOffset: start, extentOffset: start + inner.length),
    );
  }

  // Wrapped just outside the selection: *|word|* -> word
  final hasOuter =
      start >= marker.length &&
      end + marker.length <= text.length &&
      text.substring(start - marker.length, start) == marker &&
      text.substring(end, end + marker.length) == marker;

  if (hasOuter) {
    final newText = text
        .replaceRange(end, end + marker.length, '')
        .replaceRange(start - marker.length, start, '');
    final newStart = start - marker.length;
    return FormatResult(
      newText,
      TextSelection(
        baseOffset: newStart,
        extentOffset: newStart + selected.length,
      ),
    );
  }

  // Not formatted yet: word -> *word*
  final wrapped = '$marker$selected$marker';
  return FormatResult(
    text.replaceRange(start, end, wrapped),
    TextSelection(
      baseOffset: start + marker.length,
      extentOffset: start + marker.length + selected.length,
    ),
  );
}

/// Builds the text selection toolbar with the formatting actions appended to
/// the platform defaults (Cut / Copy / Paste / Select all).
///
/// Uses Flutter's own `contextMenuBuilder` rather than a rich-text editor
/// package: the stored format *is* WhatsApp's marker syntax, so there is
/// nothing to serialise and nothing to lose in a round trip.
Widget buildFormatContextMenu(
  BuildContext context,
  EditableTextState editableState,
) {
  final l10n = AppL10n.of(context);
  final buttonItems = editableState.contextMenuButtonItems;

  String labelFor(TextFormat format) => switch (format) {
    TextFormat.bold => l10n.fmtBold,
    TextFormat.italic => l10n.fmtItalic,
    TextFormat.strikethrough => l10n.fmtStrike,
    TextFormat.monospace => l10n.fmtMono,
  };

  final selection = editableState.textEditingValue.selection;
  if (selection.isValid && !selection.isCollapsed) {
    for (final format in TextFormat.values) {
      buttonItems.add(
        ContextMenuButtonItem(
          label: labelFor(format),
          onPressed: () {
            final value = editableState.textEditingValue;
            final result = applyMarker(value.text, value.selection, format);
            editableState.userUpdateTextEditingValue(
              TextEditingValue(text: result.text, selection: result.selection),
              SelectionChangedCause.toolbar,
            );
            // Keep the toolbar up so a second format can be applied to the
            // same span without reselecting it.
            editableState.hideToolbar();
          },
        ),
      );
    }
  }

  return AdaptiveTextSelectionToolbar.buttonItems(
    anchors: editableState.contextMenuAnchors,
    buttonItems: buttonItems,
  );
}
