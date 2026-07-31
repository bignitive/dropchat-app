import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/flavor_config.dart';
import 'ad_log.dart';
import 'ad_policy.dart';
import 'app_open_ad_manager.dart';
import 'consent_manager.dart';
import 'interstitial_ad_manager.dart';

/// Owns ad SDK state: consent, initialisation, and the cross-cutting flags
/// that stop different ad formats from colliding with each other.
class AdService {
  AdService._();

  static final AdService instance = AdService._();

  final ConsentManager _consent = ConsentManager();

  /// Defaults to false so that any failure anywhere in the init chain simply
  /// means "no ads", never a blocked or crashing app.
  bool _canRequestAds = false;
  bool get canRequestAds => _canRequestAds;

  bool _initialized = false;

  /// True while an interstitial or app-open ad owns the screen. Guards against
  /// two full-screen formats trying to show at once.
  bool _showingFullScreenAd = false;
  bool get isShowingFullScreenAd => _showingFullScreenAd;

  bool _suppressNextAppOpen = false;

  late final InterstitialAdManager interstitial = InterstitialAdManager(
    adUnitId: AppConfig.interstitialAdUnitId,
  );

  late final AppOpenAdManager appOpen = AppOpenAdManager(
    adUnitId: AppConfig.appOpenAdUnitId,
  );

  /// Gathers consent then initialises the SDK.
  ///
  /// Bounded by [AdPolicy.initTimeout] and fully guarded: the splash awaits
  /// this, so it must never throw and never hang.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      await _runInitChain().timeout(AdPolicy.initTimeout);
    } on TimeoutException {
      adLog('Ad initialisation timed out; continuing without ads');
    } catch (e) {
      adLog('Ad initialisation failed', error: e);
    }
  }

  Future<void> _runInitChain() async {
    final consentGathered = Completer<void>();
    _consent.gatherConsent((error) {
      if (error != null) adLog('Consent gathering error: ${error.message}');
      if (!consentGathered.isCompleted) consentGathered.complete();
    });
    await consentGathered.future;

    _canRequestAds = await _consent.canRequestAds();
    if (!_canRequestAds) {
      adLog('Consent withheld; ads disabled for this session');
      return;
    }

    await MobileAds.instance.initialize();
    adLog('Mobile Ads SDK initialised');

    // Preload the full-screen formats so the first send and the first resume
    // have something ready rather than showing nothing.
    interstitial.preload();
    appOpen.preload();
  }

  Future<bool> isPrivacyOptionsRequired() => _consent.isPrivacyOptionsRequired();

  void showPrivacyOptionsForm(void Function(FormError?) onDismissed) =>
      _consent.showPrivacyOptionsForm(onDismissed);

  void beginFullScreenAd() => _showingFullScreenAd = true;
  void endFullScreenAd() => _showingFullScreenAd = false;

  /// Call immediately before handing off to another app.
  ///
  /// Without this, every send produces an app-open ad the moment the user
  /// comes back from WhatsApp — the single worst ad moment in the app.
  void suppressNextAppOpen() => _suppressNextAppOpen = true;

  /// Reads and clears the suppression flag.
  bool consumeAppOpenSuppression() {
    final suppressed = _suppressNextAppOpen;
    _suppressNextAppOpen = false;
    return suppressed;
  }
}
