// ignore_for_file: constant_identifier_names, non_constant_identifier_names

/// Convenience top-level getters that delegate to [AppConfig].
///
/// This preserves the existing call-site naming so no other file
/// needs to change when switching between `--dart-define` approaches.
import 'package:dropchat/config/flavor_config.dart';

String get AdUnitId_BannerAd => AppConfig.bannerAdUnitId;
String get AdUnitId_Interstitial => AppConfig.interstitialAdUnitId;
String get AdUnitId_Rewarded => AppConfig.rewardedAdUnitId;
String get AdUnitId_AppOpen => AppConfig.appOpenAdUnitId;
String get AdUnitId_Native => AppConfig.nativeAdUnitId;