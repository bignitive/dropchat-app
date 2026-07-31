/// Maps between list-row indices and data indices when ads are interleaved.
///
/// Pure and dependency-free so the arithmetic can be tested directly — the
/// previous inline version shipped a dangling trailing ad whenever the item
/// count was an exact multiple of the interval.
class AdSlotLayout {
  const AdSlotLayout({required this.itemCount, required this.interval});

  /// Number of real data items.
  final int itemCount;

  /// An ad is placed after every [interval] items.
  final int interval;

  /// One ad plus the items preceding it.
  int get _blockSize => interval + 1;

  /// Ads never trail the list: with exactly [interval] items there is nothing
  /// after the ad, so it is dropped. Hence `(n - 1) ~/ interval`.
  int get adCount => itemCount <= interval ? 0 : (itemCount - 1) ~/ interval;

  /// Total rows to build, data plus ads.
  int get rowCount => itemCount + adCount;

  /// Whether row [index] is an ad slot.
  bool isAd(int index) => index % _blockSize == interval;

  /// The data index backing non-ad row [index].
  int dataIndex(int index) => index - (index ~/ _blockSize);

  /// Stable identity for an ad slot, so `ListView` recycling cannot swap ad
  /// state between two different positions.
  int adSlot(int index) => index ~/ _blockSize;
}
