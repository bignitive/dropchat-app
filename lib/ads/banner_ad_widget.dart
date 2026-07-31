import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_log.dart';
import 'ad_policy.dart';
import 'ad_service.dart';

/// An anchored adaptive banner sized to the device width.
///
/// Fixes three problems with the previous implementation:
///  - the slot reserves its height up front, so the list never jumps when an
///    ad arrives or fails;
///  - [AutomaticKeepAliveClientMixin] stops `ListView` recycling from
///    disposing and re-requesting the ad every time it scrolls off screen;
///  - the size is adaptive rather than a hardcoded 320x50, which is wrong on
///    anything wider than a phone.
class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({
    super.key,
    required this.adUnitId,
    this.reservedHeight = AdPolicy.bannerSlotHeight,
  });

  final String adUnitId;
  final double reservedHeight;

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget>
    with AutomaticKeepAliveClientMixin {
  BannerAd? _ad;
  bool _loaded = false;
  bool _requested = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Deferred to here rather than initState because the adaptive size needs
    // the screen width from MediaQuery.
    if (!_requested) {
      _requested = true;
      _load();
    }
  }

  Future<void> _load() async {
    if (!AdService.instance.canRequestAds) return;

    final width = MediaQuery.sizeOf(context).width.truncate();
    final size =
        await AdSize.getLargeAnchoredAdaptiveBannerAdSizeWithOrientation(
          Orientation.portrait,
          width,
        ) ??
        AdSize.banner;

    if (!mounted) return;

    final ad = BannerAd(
      adUnitId: widget.adUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (!mounted) return;
          setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          adLog('Banner failed to load', error: error);
          ad.dispose();
          if (!mounted) return;
          setState(() => _loaded = false);
        },
      ),
    );

    _ad = ad;
    await ad.load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final ad = _ad;
    return SizedBox(
      height: widget.reservedHeight,
      width: double.infinity,
      child:
          _loaded && ad != null
              ? Center(
                child: SizedBox(
                  width: ad.size.width.toDouble(),
                  height: ad.size.height.toDouble(),
                  child: AdWidget(ad: ad),
                ),
              )
              : const SizedBox.shrink(),
    );
  }
}
