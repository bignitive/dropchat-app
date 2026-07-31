import 'package:dropchat/widgets/format_toolbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TextSelection sel(int base, int extent) =>
      TextSelection(baseOffset: base, extentOffset: extent);

  /// The substring the returned selection covers — what stays highlighted.
  String selected(FormatResult r) =>
      r.text.substring(r.selection.start, r.selection.end);

  group('applyMarker wraps', () {
    test('a word in the middle of a sentence', () {
      final r = applyMarker('hello world', sel(6, 11), TextFormat.bold);
      expect(r.text, 'hello *world*');
      expect(selected(r), 'world');
    });

    test('using the right marker for each format', () {
      expect(applyMarker('x', sel(0, 1), TextFormat.bold).text, '*x*');
      expect(applyMarker('x', sel(0, 1), TextFormat.italic).text, '_x_');
      expect(applyMarker('x', sel(0, 1), TextFormat.strikethrough).text, '~x~');
      expect(applyMarker('x', sel(0, 1), TextFormat.monospace).text, '`x`');
    });

    test('a multi-word span', () {
      final r = applyMarker('a b c', sel(0, 3), TextFormat.italic);
      expect(r.text, '_a b_ c');
      expect(selected(r), 'a b');
    });

    test('and allows a second format to nest around the first', () {
      final first = applyMarker('word', sel(0, 4), TextFormat.bold);
      final second = applyMarker(
        first.text,
        first.selection,
        TextFormat.italic,
      );
      expect(second.text, '*_word_*');
      expect(selected(second), 'word');
    });
  });

  group('applyMarker unwraps', () {
    test('when the markers are inside the selection', () {
      final r = applyMarker('*word*', sel(0, 6), TextFormat.bold);
      expect(r.text, 'word');
      expect(selected(r), 'word');
    });

    test('when the markers sit just outside the selection', () {
      // The state right after wrapping: selection covers the inner text only.
      final r = applyMarker('*word*', sel(1, 5), TextFormat.bold);
      expect(r.text, 'word');
      expect(selected(r), 'word');
    });

    test('so that wrapping then unwrapping is a round trip', () {
      const original = 'hello world';
      final wrapped = applyMarker(original, sel(6, 11), TextFormat.strikethrough);
      final unwrapped = applyMarker(
        wrapped.text,
        wrapped.selection,
        TextFormat.strikethrough,
      );
      expect(unwrapped.text, original);
      expect(selected(unwrapped), 'world');
    });

    test('only for the matching marker', () {
      // Applying italic to a bold span nests rather than unwrapping.
      final r = applyMarker('*word*', sel(0, 6), TextFormat.italic);
      expect(r.text, '_*word*_');
    });
  });

  group('applyMarker leaves text alone', () {
    test('for a collapsed selection', () {
      final r = applyMarker('hello', sel(2, 2), TextFormat.bold);
      expect(r.text, 'hello');
      expect(r.selection, sel(2, 2));
    });

    test('for an invalid selection', () {
      const invalid = TextSelection.collapsed(offset: -1);
      final r = applyMarker('hello', invalid, TextFormat.bold);
      expect(r.text, 'hello');
    });
  });

  test('handles a selection at the very start and end of the text', () {
    final r = applyMarker('abc', sel(0, 3), TextFormat.monospace);
    expect(r.text, '`abc`');
    expect(selected(r), 'abc');

    final back = applyMarker(r.text, r.selection, TextFormat.monospace);
    expect(back.text, 'abc');
  });
}
