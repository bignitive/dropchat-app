import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Every ad frequency in the app, in one place.
///
/// These start deliberately conservative. Banner-every-6 plus
/// interstitial-every-3 keeps the app well clear of AdMob's "ad heavy" and
/// "accidental click" enforcement while the listing is young; dial them up
/// once impressions and policy standing are established.
class AdPolicy {
  AdPolicy._();

  /// A banner is inserted after every Nth row in the Messages list. Never as
  /// the final row — see `AdInterleavedList`.
  static const int messagesListAdInterval = 4;

  /// Same, for the Numbers list.
  static const int numbersListAdInterval = 6;

  /// An interstitial is shown on every Nth send.
  static const int interstitialEveryNSends = 2;

  /// Native ad pinned above the bottom navigation bar.
  static const bool nativeOnTabs = true;

  /// Native ad below the settings footer.
  static const bool nativeOnSettings = true;

  /// Square native ad inside the exit confirmation dialog.
  static const bool nativeOnExitDialog = true;

  static const bool appOpenOnResume = true;

  /// AdMob discards app-open ads that have been cached this long.
  static const Duration appOpenExpiry = Duration(hours: 4);

  /// Hard ceiling on how long a send will wait for an interstitial to finish.
  /// If the ad hangs, the WhatsApp handoff happens anyway — the user's action
  /// always wins.
  static const Duration interstitialShowTimeout = Duration(seconds: 8);

  /// Overall budget for consent gathering plus SDK init on the splash.
  static const Duration initTimeout = Duration(seconds: 6);

  /// Height reserved for a list banner slot before it loads, so the list
  /// never jumps as ads arrive.
  static const double bannerSlotHeight = 60;

  /// From `gnt_small_template_view.xml`: the template's content box is
  /// constrained `H,4:1`, so it needs `width / 4` of height.
  static const double nativeSmallAspectRatio = 4.0;

  /// From `gnt_medium_template_view.xml`: the NativeAdView is a fixed 350dp.
  static const double nativeMediumHeight = 350;

  /// The height [type] needs at [width] for every asset to fall *inside* the
  /// NativeAdView.
  ///
  /// Giving a native ad less than this does not merely crop it: the small
  /// template's root NativeAdView is `match_parent` while its content is
  /// ratio-constrained and centre-aligned, so the content overflows the ad
  /// view itself and AdMob's validator reports "advertiser assets outside
  /// native ad view". Rounded up — landing a fraction short still violates it.
  static double nativeSlotHeight(TemplateType type, double width) =>
      switch (type) {
        TemplateType.medium => nativeMediumHeight,
        TemplateType.small => (width / nativeSmallAspectRatio).ceilToDouble(),
      };

  /// Gap between the exit dialog's ad and its buttons. Deliberately generous:
  /// an ad directly above Cancel/Exit is the classic accidental-click layout
  /// that AdMob enforces against.
  static const double exitDialogAdButtonGap = 20;
}
