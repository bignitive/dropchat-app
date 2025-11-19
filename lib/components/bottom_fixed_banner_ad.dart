import 'package:dropchat/components/reusable_banner_ad.dart';
import 'package:dropchat/constants/ad_unit_id.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class BottomFixedBannerAd extends StatelessWidget {
  final BuildContext parentContext;

  const BottomFixedBannerAd(this.parentContext, {super.key});

  @override
  Widget build(BuildContext context) {
    // We use FutureBuilder since AdSize method is async
    return FutureBuilder<AdSize?>(
      future: AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
        MediaQuery.sizeOf(parentContext).width.truncate(),
      ),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox.shrink(); // or a loader
        }

        final adSize = snapshot.data;
        if (adSize == null) {
          return const SizedBox.shrink(); // Could not get banner size
        }

        return Align(
          alignment: Alignment.bottomCenter,
          child: ReusableBannerAd(
            adSize: adSize,
            adUnitId: AdUnitId_BannerAdUnit,
          ),
        );
      },
    );
  }
}
