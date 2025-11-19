import 'package:google_mobile_ads/google_mobile_ads.dart';

class AppOpenAdWrapper {
  final String adUnitId;
  AppOpenAd? _ad;
  bool _isLoading = false;

  AppOpenAdWrapper({required this.adUnitId}) {
    _load();
  }

  void _load() {
    if (_isLoading) return;
    _isLoading = true;

    AppOpenAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _ad = ad;
          _isLoading = false;
        },
        onAdFailedToLoad: (error) {
          _isLoading = false;
          _ad = null;
        },
      ),
    );
  }

  Future<void> show() async {
    if (_ad == null) {
      _load();
      return;
    }

    _ad!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _ad = null;
        _load();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _ad = null;
        _load();
      },
    );

    await _ad!.show();
  }
}
