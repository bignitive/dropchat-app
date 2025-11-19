import 'package:dropchat/components/admob/native_ad_component.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class NativeAdListWrapper extends StatelessWidget {
  final String adUnitId;

  const NativeAdListWrapper({super.key, required this.adUnitId});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: NativeAdComponent(
        adUnitId: adUnitId,
        templateType: TemplateType.small,
      ),
    );
  }
}
