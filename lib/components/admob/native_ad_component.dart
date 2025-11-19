import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class NativeAdComponent extends StatefulWidget {
  final String adUnitId;
  final TemplateType templateType; // small / medium
  final double? height;

  const NativeAdComponent({
    Key? key,
    required this.adUnitId,
    this.templateType = TemplateType.small,
    this.height,
  }) : super(key: key);

  @override
  _NativeAdComponentState createState() => _NativeAdComponentState();
}

class _NativeAdComponentState extends State<NativeAdComponent> {
  NativeAd? _nativeAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadNativeAd();
  }

  void _loadNativeAd() {
    _nativeAd = NativeAd(
      adUnitId: widget.adUnitId,
      factoryId: 'nativeAd', // or your own registered factory
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _isLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, err) {
          ad.dispose();
          print('NativeAd failed to load: $err');
        },
      ),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: widget.templateType,
      ),
    )..load();
  }

  @override
  void dispose() {
    _nativeAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded || _nativeAd == null) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: widget.height ?? 120,
      child: AdWidget(ad: _nativeAd!),
    );
  }
}
