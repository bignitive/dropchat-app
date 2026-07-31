import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_log.dart';
import 'ad_policy.dart';
import 'ad_service.dart';

/// Loads and shows the interstitial that runs on every Nth send.
class InterstitialAdManager {
  InterstitialAdManager({required this.adUnitId});

  final String adUnitId;

  InterstitialAd? _ad;
  bool _loading = false;

  bool get isReady => _ad != null;

  void preload() {
    if (_ad != null || _loading) return;
    if (!AdService.instance.canRequestAds) return;

    _loading = true;
    InterstitialAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _ad = ad;
          _loading = false;
          adLog('Interstitial loaded');
        },
        onAdFailedToLoad: (error) {
          _ad = null;
          _loading = false;
          adLog('Interstitial failed to load', error: error);
        },
      ),
    );
  }

  /// Shows the ad if one is ready, then runs [next] once it is dismissed.
  ///
  /// [next] is the WhatsApp handoff, and it always runs: if no ad is loaded it
  /// runs immediately, and if the ad hangs it runs anyway after
  /// [AdPolicy.interstitialShowTimeout]. The user's send never gets stuck
  /// behind an ad.
  Future<void> showThenRun(FutureOr<void> Function() next) async {
    final ad = _ad;
    if (ad == null || AdService.instance.isShowingFullScreenAd) {
      await next();
      return;
    }

    // Hand ownership over now so a failure below can't show the same ad twice.
    _ad = null;

    final dismissed = Completer<void>();
    void finish() {
      if (!dismissed.isCompleted) dismissed.complete();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        preload();
        finish();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        adLog('Interstitial failed to show', error: error);
        ad.dispose();
        preload();
        finish();
      },
    );

    AdService.instance.beginFullScreenAd();
    try {
      unawaited(ad.show());
      await dismissed.future.timeout(
        AdPolicy.interstitialShowTimeout,
        onTimeout: () => adLog('Interstitial show timed out; continuing'),
      );
    } finally {
      AdService.instance.endFullScreenAd();
    }

    await next();
  }

  void dispose() {
    _ad?.dispose();
    _ad = null;
  }
}
