import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../theme.dart';
import 'ad_log.dart';
import 'ad_policy.dart';
import 'ad_service.dart';

/// A small native ad rendered through the platform template.
///
/// The template is styled from the current [ThemeData] so the ad does not sit
/// on a white card in dark mode.
///
/// Unlike the banner slots, these are pinned singletons rather than list rows,
/// so they collapse to nothing when unavailable instead of reserving height —
/// an empty gap above the nav bar would look like a layout bug.
class NativeAdWidget extends StatefulWidget {
  const NativeAdWidget({
    super.key,
    required this.adUnitId,
    this.templateType = TemplateType.small,
  });

  final String adUnitId;
  final TemplateType templateType;

  @override
  State<NativeAdWidget> createState() => _NativeAdWidgetState();
}

class _NativeAdWidgetState extends State<NativeAdWidget> {
  NativeAd? _ad;
  bool _loaded = false;
  bool _requested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested) return;
    _requested = true;
    _load();
  }

  void _load() {
    if (!AdService.instance.canRequestAds) return;

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isLight = theme.brightness == Brightness.light;

    NativeTemplateTextStyle text(Color color, double size) =>
        NativeTemplateTextStyle(
          textColor: color,
          backgroundColor: Colors.transparent,
          size: size,
        );

    final ad = NativeAd(
      adUnitId: widget.adUnitId,
      // Registered natively in MainActivity.kt, but nativeTemplateStyle below
      // takes precedence at render time (FlutterNativeAd.onNativeAdLoaded), so
      // the Google template is what actually draws. factoryId is kept only as
      // the fallback for a caller that omits the template style.
      factoryId: 'nativeAd',
      request: const AdRequest(),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: widget.templateType,
        mainBackgroundColor: isLight ? Colors.white : cs.surfaceContainerLow,
        cornerRadius: 16,
        primaryTextStyle: text(isLight ? AppColors.ink : cs.onSurface, 14),
        secondaryTextStyle: text(
          isLight ? AppColors.inkFaint : cs.onSurfaceVariant,
          12,
        ),
        tertiaryTextStyle: text(
          isLight ? AppColors.inkFaint : cs.onSurfaceVariant,
          12,
        ),
        callToActionTextStyle: NativeTemplateTextStyle(
          textColor: cs.onPrimary,
          backgroundColor: AppColors.primary,
          size: 14,
        ),
      ),
      listener: NativeAdListener(
        onAdLoaded: (_) {
          if (!mounted) return;
          setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          adLog('Native ad failed to load', error: error);
          ad.dispose();
          if (!mounted) return;
          setState(() => _loaded = false);
        },
      ),
    );

    _ad = ad;
    ad.load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (!_loaded || ad == null) return const SizedBox.shrink();

    // The height is derived from the width because the small template is
    // ratio-constrained. Callers deliberately cannot override it — a slot
    // shorter than this pushes assets outside the NativeAdView.
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : MediaQuery.sizeOf(context).width;

        return SizedBox(
          height: AdPolicy.nativeSlotHeight(widget.templateType, width),
          width: double.infinity,
          child: AdWidget(ad: ad),
        );
      },
    );
  }
}
