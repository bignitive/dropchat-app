import 'package:dropchat/components/admob/banner_ad_component.dart';
import 'package:dropchat/constants/ad_unit_id.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class BottomFixedBannerAd extends StatelessWidget {
  final BuildContext parentContext;

  const BottomFixedBannerAd(this.parentContext, {super.key});

  @override
  Widget build(BuildContext context) {
    // Full-width banner irrespective of orientation.
    return Align(
      alignment: Alignment.bottomCenter,
      child: BannerAdComponent(
        adSize: const AdSize(width: 320, height: 50),
        adUnitId: AdUnitId_BannerAd,
      ),
    );
  }
}