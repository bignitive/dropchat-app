import 'package:dropchat/ads/ad_policy.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Common logical widths: small phone, typical phone, large phone, foldable,
/// tablet, and a settings row inset by 16dp on each side.
const _widths = <double>[320, 360, 379, 411, 428, 600, 720, 800];

void main() {
  group('nativeSlotHeight — small template', () {
    test('never returns less than the template needs at any width', () {
      // The template's content box is ratio-constrained H,4:1 and centred
      // inside a match_parent NativeAdView. Anything shorter than width/4 puts
      // the icon, CTA and "Ad" badge outside the ad view — the exact thing
      // AdMob's validator rejects.
      for (final width in _widths) {
        final height = AdPolicy.nativeSlotHeight(TemplateType.small, width);
        expect(
          height,
          greaterThanOrEqualTo(width / AdPolicy.nativeSmallAspectRatio),
          reason: 'at width $width the ad would be clipped',
        );
      }
    });

    test('rounds up rather than down, so it never lands a fraction short', () {
      // 379 / 4 = 94.75 -> must be 95, not 94.
      expect(AdPolicy.nativeSlotHeight(TemplateType.small, 379), 95);
      expect(AdPolicy.nativeSlotHeight(TemplateType.small, 411), 103);
      // Exact divisions stay exact.
      expect(AdPolicy.nativeSlotHeight(TemplateType.small, 400), 100);
    });

    test('grows with width instead of staying fixed', () {
      final narrow = AdPolicy.nativeSlotHeight(TemplateType.small, 360);
      final wide = AdPolicy.nativeSlotHeight(TemplateType.small, 720);
      expect(wide, greaterThan(narrow));
    });

    test('regression: is taller than the old hardcoded 92dp on real phones', () {
      // The bug this replaces: a fixed 92dp slot, which was already too short
      // on anything wider than 368dp — i.e. most phones.
      for (final width in [411.0, 428.0, 600.0]) {
        expect(
          AdPolicy.nativeSlotHeight(TemplateType.small, width),
          greaterThan(92),
          reason: 'width $width regressed to the old clipped height',
        );
      }
    });
  });

  group('nativeSlotHeight — medium template', () {
    test('is the fixed height the layout declares, whatever the width', () {
      // gnt_medium_template_view.xml pins the NativeAdView to 350dp, so the
      // slot must not be derived from width here.
      for (final width in _widths) {
        expect(
          AdPolicy.nativeSlotHeight(TemplateType.medium, width),
          AdPolicy.nativeMediumHeight,
          reason: 'width $width should not change the medium template height',
        );
      }
    });

    test('regression: is taller than the 300dp the exit dialog used to pass', () {
      expect(AdPolicy.nativeMediumHeight, greaterThan(300));
    });
  });
}
