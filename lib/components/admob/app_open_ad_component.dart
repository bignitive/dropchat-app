import 'package:google_mobile_ads/google_mobile_ads.dart';

class AppOpenAdComponent {
  AppOpenAd? _appOpenAd;
  bool _isLoaded = false;
  DateTime? _loadedAt;

  final String adUnitId;

  AppOpenAdComponent({required this.adUnitId}) {
    _loadAd();
  }

  bool get _isExpired {
    if (_loadedAt == null) return true;
    final now = DateTime.now();
    return now.difference(_loadedAt!).inHours >= 4;
  }

  void _loadAd() {
    AppOpenAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpenAd = ad;
          _isLoaded = true;
          _loadedAt = DateTime.now();

          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _loadAd(); // Reload after closing
            },
            onAdFailedToShowFullScreenContent: (ad, err) {
              ad.dispose();
              _loadAd();
            },
          );

          print("AppOpenAd loaded");
        },
        onAdFailedToLoad: (err) {
          print("AppOpenAd failed to load: $err");
          _isLoaded = false;
        },
      ),
    );
  }

  /// Called on resume or app start
  void showIfAvailable() {
    if (_isLoaded && _appOpenAd != null && !_isExpired) {
      _appOpenAd!.show();
      _isLoaded = false;
      _appOpenAd = null;
    } else {
      _loadAd(); // Reload if expired or not ready
      print("AppOpenAd not ready yet or expired");
    }
  }

  void dispose() {
    _appOpenAd?.dispose();
  }
}
