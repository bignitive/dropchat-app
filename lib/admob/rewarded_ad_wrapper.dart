import 'package:google_mobile_ads/google_mobile_ads.dart';

class RewardedAdWrapper {
  RewardedAd? _ad;
  bool _loaded = false;
  final String adUnitId;

  RewardedAdWrapper(this.adUnitId) {
    _load();
  }

  void _load() {
    RewardedAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _ad = ad;
          _loaded = true;

          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _load(); // reload for next use
            },
            onAdFailedToShowFullScreenContent: (ad, err) {
              ad.dispose();
              _load();
            },
          );

          print("Rewarded loaded");
        },
        onAdFailedToLoad: (err) {
          print("Rewarded failed: $err");
          _loaded = false;
        },
      ),
    );
  }

  /// Make instance callable: rewardedAd() will show the ad
  void call({required OnUserEarnedRewardCallback onReward}) {
    if (_loaded && _ad != null) {
      _ad!.show(
        onUserEarnedReward: (ad, reward) {
          onReward(ad, reward); // forward both arguments
        },
      );
      _loaded = false;
      _ad = null;
    } else {
      print("RewardedAd not ready yet");
      _load();
    }
  }
}
