import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_log.dart';
import 'ad_policy.dart';
import 'ad_service.dart';

/// Loads and shows the app-open ad that runs when the app returns to the
/// foreground.
class AppOpenAdManager {
  AppOpenAdManager({required this.adUnitId});

  final String adUnitId;

  AppOpenAd? _ad;
  DateTime? _loadedAt;
  bool _loading = false;

  /// AdMob will not serve a cached app-open ad indefinitely; anything older
  /// than four hours must be discarded and re-requested.
  bool get _isExpired {
    final loadedAt = _loadedAt;
    if (loadedAt == null) return true;
    return DateTime.now().difference(loadedAt) >= AdPolicy.appOpenExpiry;
  }

  bool get isReady => _ad != null && !_isExpired;

  void preload() {
    if (_loading || isReady) return;
    if (!AdService.instance.canRequestAds) return;

    _loading = true;
    AppOpenAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _ad = ad;
          _loadedAt = DateTime.now();
          _loading = false;
          adLog('App-open ad loaded');
        },
        onAdFailedToLoad: (error) {
          _ad = null;
          _loadedAt = null;
          _loading = false;
          adLog('App-open ad failed to load', error: error);
        },
      ),
    );
  }

  /// Shows the ad if one is cached and fresh; otherwise starts loading one for
  /// the next resume.
  void showIfAvailable() {
    if (AdService.instance.isShowingFullScreenAd) return;

    final ad = _ad;
    if (ad == null || _isExpired) {
      ad?.dispose();
      _ad = null;
      _loadedAt = null;
      preload();
      return;
    }

    _ad = null;
    _loadedAt = null;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        AdService.instance.endFullScreenAd();
        preload();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        adLog('App-open ad failed to show', error: error);
        ad.dispose();
        AdService.instance.endFullScreenAd();
        preload();
      },
    );

    AdService.instance.beginFullScreenAd();
    ad.show();
  }

  void dispose() {
    _ad?.dispose();
    _ad = null;
  }
}
