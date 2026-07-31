package com.bignitive.dropchat

import android.view.LayoutInflater
import android.widget.Button
import android.widget.ImageView
import android.widget.TextView
import com.google.android.gms.ads.nativead.NativeAd
import com.google.android.gms.ads.nativead.NativeAdView
// google_mobile_ads 9 promoted NativeAdFactory from a nested interface on
// GoogleMobileAdsPlugin to a top-level type in the same package.
import io.flutter.plugins.googlemobileads.NativeAdFactory

class NativeAdFactoryExample(
    private val inflater: LayoutInflater
) : NativeAdFactory {

    override fun createNativeAd(
        nativeAd: NativeAd,
        customOptions: MutableMap<String, Any>?
    ): NativeAdView {

        val adView = inflater.inflate(R.layout.native_ad_layout, null) as NativeAdView

        adView.headlineView = adView.findViewById(R.id.ad_headline)
        adView.bodyView = adView.findViewById(R.id.ad_body)
        adView.iconView = adView.findViewById(R.id.ad_app_icon)
        adView.callToActionView = adView.findViewById(R.id.ad_call_to_action)
        adView.mediaView = adView.findViewById(R.id.ad_media)

        // Assign the text & views
        (adView.headlineView as TextView).text = nativeAd.headline

        val body = nativeAd.body
        if (body == null) {
            adView.bodyView?.visibility = TextView.GONE
        } else {
            (adView.bodyView as TextView).text = body
            adView.bodyView?.visibility = TextView.VISIBLE
        }

        val icon = nativeAd.icon
        if (icon == null) {
            adView.iconView?.visibility = ImageView.GONE
        } else {
            (adView.iconView as ImageView).setImageDrawable(icon.drawable)
            adView.iconView?.visibility = ImageView.VISIBLE
        }

        (adView.callToActionView as Button).text = nativeAd.callToAction

        adView.setNativeAd(nativeAd)
        return adView
    }
}
