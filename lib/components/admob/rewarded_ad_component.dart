import 'package:google_mobile_ads/google_mobile_ads.dart';

class RewardedAdComponent {
  RewardedAd? _rewardedAd;
  bool _isLoaded = false;

  final String adUnitId;

  RewardedAdComponent({required this.adUnitId}) {
    _load();
  }

  void _load() {
    RewardedAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isLoaded = true;

          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _load(); // Reload automatically
            },
            onAdFailedToShowFullScreenContent: (ad, err) {
              ad.dispose();
              _load(); // Reload on failure
            },
          );

          print("RewardedAd loaded");
        },
        onAdFailedToLoad: (err) {
          print("RewardedAd failed to load: $err");
          _isLoaded = false;
        },
      ),
    );
  }

  /// Show and receive reward callback
  void show({required OnUserEarnedRewardCallback onUserEarnedReward}) {
    if (_isLoaded && _rewardedAd != null) {
      _rewardedAd!.show(onUserEarnedReward: onUserEarnedReward);
      _isLoaded = false;
      _rewardedAd = null;
    } else {
      print("RewardedAd not loaded yet");
    }
  }

  void dispose() {
    _rewardedAd?.dispose();
  }
}
