/// Central app configuration.
///
/// Reads the active flavor from `--dart-define=FLAVOR=...`.
/// Run with:
///   flutter run --dart-define=FLAVOR=dev
///   flutter run --dart-define=FLAVOR=main
///   flutter build appbundle --dart-define=FLAVOR=main
class AppConfig {
  AppConfig._();

  /// The active flavor passed via --dart-define. Defaults to `dev`.
  static const String flavor =
      String.fromEnvironment('FLAVOR', defaultValue: 'dev');

  static bool get isDev => flavor == 'dev';
  static bool get isMain => flavor == 'main';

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
  static String get rewardedAdUnitId =>
      isDev ? _testRewarded : _prodRewarded;
  static String get appOpenAdUnitId => isDev ? _testAppOpen : _prodAppOpen;
  static String get nativeAdUnitId => isDev ? _testNative : _prodNative;
}