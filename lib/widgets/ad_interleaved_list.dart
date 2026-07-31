import 'package:flutter/material.dart';

import '../ads/ad_policy.dart';
import '../ads/ad_service.dart';
import '../ads/ad_slot_layout.dart';
import '../ads/banner_ad_widget.dart';
import '../config/flavor_config.dart';

/// A pull-to-refresh list with a banner ad after every [interval] items.
///
/// Used by both the Messages and Numbers tabs so the placement mechanics live
/// in exactly one place, while each tab dials its own rate via [AdPolicy].
class AdInterleavedList<T> extends StatelessWidget {
  const AdInterleavedList({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.onRefresh,
    required this.interval,
    this.padding = const EdgeInsets.only(top: 4, bottom: 96),
  });

  final List<T> items;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final Future<void> Function() onRefresh;

  /// Rows between ads. Callers pass the list-specific [AdPolicy] constant
  /// rather than sharing one rate across Messages and Numbers.
  final int interval;

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    // With consent withheld there is nothing to show, so skip the ad rows
    // entirely rather than rendering empty reserved space.
    final showAds = AdService.instance.canRequestAds;
    final layout = AdSlotLayout(
      itemCount: items.length,
      interval: showAds ? interval : items.length + 1,
    );

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: padding,
        itemCount: layout.rowCount,
        itemBuilder: (context, index) {
          if (layout.isAd(index)) {
            return Padding(
              // ValueKey keeps each slot's ad bound to its position when the
              // ListView recycles elements during a scroll.
              key: ValueKey('ad_slot_${layout.adSlot(index)}'),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: BannerAdWidget(adUnitId: AppConfig.bannerAdUnitId),
            );
          }

          final dataIndex = layout.dataIndex(index);
          return itemBuilder(context, items[dataIndex], dataIndex);
        },
      ),
    );
  }
}
