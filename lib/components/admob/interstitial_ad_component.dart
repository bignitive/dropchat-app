import 'package:google_mobile_ads/google_mobile_ads.dart';

class InterstitialAdComponent {
  InterstitialAd? _interstitialAd;
  bool _isAdLoaded = false;

  final String adUnitId;

  InterstitialAdComponent({required this.adUnitId}) {
    _loadInterstitialAd();
  }

  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isAdLoaded = true;

          // Attach lifecycle events
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _loadInterstitialAd(); // Auto-reload for next use
            },
            onAdFailedToShowFullScreenContent: (ad, err) {
              ad.dispose();
              _loadInterstitialAd(); // Reload on failure
            },
          );

          print("InterstitialAd loaded");
        },
        onAdFailedToLoad: (err) {
          print("InterstitialAd failed to load: $err");
          _isAdLoaded = false;

          // Retry after delay if needed
        },
      ),
    );
  }

  /// Public method to show the ad safely
  void show() {
    if (_isAdLoaded && _interstitialAd != null) {
      _interstitialAd!.show();
      _isAdLoaded = false;
      _interstitialAd = null;
    } else {
      print("InterstitialAd not ready yet");
    }
  }

  void dispose() {
    _interstitialAd?.dispose();
  }
}
