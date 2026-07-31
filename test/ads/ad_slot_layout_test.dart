import 'package:dropchat/ads/ad_slot_layout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// Walks every row of a layout and returns the data indices it produced.
  List<int> dataIndices(AdSlotLayout layout) => [
    for (var i = 0; i < layout.rowCount; i++)
      if (!layout.isAd(i)) layout.dataIndex(i),
  ];

  group('with the default interval of 6', () {
    test('every data item is rendered exactly once, in order', () {
      for (final n in [0, 1, 2, 5, 6, 7, 11, 12, 13, 18, 19, 40, 101]) {
        final layout = AdSlotLayout(itemCount: n, interval: 6);
        expect(
          dataIndices(layout),
          List.generate(n, (i) => i),
          reason: 'itemCount $n must map to data indices 0..${n - 1}',
        );
      }
    });

    test('the final row is never an ad', () {
      for (var n = 1; n <= 60; n++) {
        final layout = AdSlotLayout(itemCount: n, interval: 6);
        expect(
          layout.isAd(layout.rowCount - 1),
          isFalse,
          reason: 'itemCount $n ends on a dangling ad',
        );
      }
    });

    test('a list no longer than the interval carries no ad', () {
      for (var n = 0; n <= 6; n++) {
        expect(
          AdSlotLayout(itemCount: n, interval: 6).adCount,
          0,
          reason: 'itemCount $n',
        );
      }
    });

    test('places ads at the expected rows', () {
      // 13 items -> ads after item 6 and item 12.
      final layout = AdSlotLayout(itemCount: 13, interval: 6);
      expect(layout.adCount, 2);
      expect(layout.rowCount, 15);
      expect(
        [
          for (var i = 0; i < layout.rowCount; i++)
            if (layout.isAd(i)) i,
        ],
        [6, 13],
      );
    });

    test('an exact multiple of the interval drops the trailing ad', () {
      // The old implementation produced an ad as the very last row here.
      final layout = AdSlotLayout(itemCount: 12, interval: 6);
      expect(layout.adCount, 1);
      expect(layout.rowCount, 13);
      expect(layout.isAd(12), isFalse);
      expect(layout.isAd(6), isTrue);
    });

    test('ad slots are numbered distinctly and in order', () {
      final layout = AdSlotLayout(itemCount: 20, interval: 6);
      final slots = [
        for (var i = 0; i < layout.rowCount; i++)
          if (layout.isAd(i)) layout.adSlot(i),
      ];
      expect(slots, slots.toSet().toList(), reason: 'slot ids must be unique');
      expect(slots, List.of(slots)..sort());
    });
  });

  group('at other intervals', () {
    test(
      'holds the same invariants when dialled up to the aggressive rate',
      () {
        for (var n = 0; n <= 40; n++) {
          final layout = AdSlotLayout(itemCount: n, interval: 4);
          expect(dataIndices(layout), List.generate(n, (i) => i));
          if (n > 0) expect(layout.isAd(layout.rowCount - 1), isFalse);
        }
      },
    );

    test('holds at an interval of 1, the densest possible', () {
      final layout = AdSlotLayout(itemCount: 5, interval: 1);
      expect(dataIndices(layout), [0, 1, 2, 3, 4]);
      expect(layout.isAd(layout.rowCount - 1), isFalse);
      expect(layout.adCount, 4);
    });
  });
}
