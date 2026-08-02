import 'package:flutter/foundation.dart';

/// Which build of the app is running. Names match the Android product
/// flavors in `android/app/build.gradle.kts`.
enum Flavor {
  /// Google test ad units. Installs alongside prod as `…dropchat.dev`.
  dev,

  /// Live ad units. The published `com.bignitive.dropchat` listing.
  ///
  /// Not called `main`: Android reserves that name for the `src/main` source
  /// set, so a product flavor cannot use it.
  prod,
}

/// Central app configuration.
///
/// The **Android product flavor is the single source of truth** — see
/// `android/app/build.gradle.kts`. `dev` carries an `applicationIdSuffix` of
/// `.dev`, and [init] reads that back off the running package name.
///
/// This deliberately replaces the old `--dart-define=FLAVOR` switch. A
/// dart-define is independent of `--flavor`, so `flutter build --flavor main`
/// on its own used to produce a production-signed bundle serving Google's
/// *test* ad units. Deriving from the applicationId makes that state
/// unrepresentable: the ad IDs cannot disagree with the artifact they ship in.
///
/// Build with:
///   flutter run   --flavor dev
///   flutter build appbundle --release --flavor prod
class AppConfig {
  AppConfig._();

  /// Suffix applied to the applicationId by the `dev` product flavor.
  static const String devSuffix = '.dev';

  static Flavor? _flavor;

  /// Resolves the flavor from [packageName], e.g. `com.bignitive.dropchat.dev`.
  ///
  /// Called once from `main()` after [AppInfo.load]. Kept separate from
  /// `AppInfo` so it can be unit-tested without a platform channel.
  static void init(String packageName) {
    _flavor = flavorForPackage(packageName);
  }

  @visibleForTesting
  static Flavor flavorForPackage(String packageName) =>
      packageName.endsWith(devSuffix) ? Flavor.dev : Flavor.prod;

  /// Defaults to [Flavor.dev] until [init] runs.
  ///
  /// The default is deliberately the *test* flavor: reading an ad unit ID
  /// before initialisation should cost an impression, never risk serving a
  /// live ad from an unidentified build.
  static Flavor get flavor => _flavor ?? Flavor.dev;

  static bool get isDev => flavor == Flavor.dev;
  static bool get isProd => flavor == Flavor.prod;

  /// Human-readable name, used in the app title.
  static String get flavorName => flavor.name;

  @visibleForTesting
  static void resetForTest() => _flavor = null;

  // ── Ad Unit IDs ──────────────────────────────────────────

  /// Google test ad IDs — safe to hardcode (published for testing).
  static const String _testBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const String _testInterstitial =
      'ca-app-pub-3940256099942544/1033173712';
  static const String _testRewarded = 'ca-app-pub-3940256099942544/5224354917';
  static const String _testAppOpen = 'ca-app-pub-3940256099942544/9257395921';
  static const String _testNative = 'ca-app-pub-3940256099942544/2247696110';

  static const String _prodBanner = 'ca-app-pub-1845043123767881/8345569508';
  static const String _prodInterstitial =
      'ca-app-pub-1845043123767881/1042273481';
  static const String _prodRewarded = 'ca-app-pub-1845043123767881/6017491892';
  static const String _prodAppOpen = 'ca-app-pub-1845043123767881/9303906889';
  static const String _prodNative = 'ca-app-pub-1845043123767881/6768300938';

  static String get bannerAdUnitId => isDev ? _testBanner : _prodBanner;
  static String get interstitialAdUnitId =>
      isDev ? _testInterstitial : _prodInterstitial;
  static String get rewardedAdUnitId => isDev ? _testRewarded : _prodRewarded;
  static String get appOpenAdUnitId => isDev ? _testAppOpen : _prodAppOpen;
  static String get nativeAdUnitId => isDev ? _testNative : _prodNative;
}
