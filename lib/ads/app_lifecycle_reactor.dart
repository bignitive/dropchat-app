import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_log.dart';
import 'ad_policy.dart';
import 'ad_service.dart';

/// Shows an app-open ad when the app returns to the foreground.
///
/// Uses the SDK's own foreground stream rather than [WidgetsBindingObserver],
/// because the latter also fires when a full-screen ad takes over the Flutter
/// view — which would make an interstitial look like a backgrounding.
class AppLifecycleReactor {
  StreamSubscription<AppState>? _subscription;

  /// The stream emits `foreground` immediately on attach. That first event is
  /// the cold start, which the splash already covers — showing an app-open ad
  /// there would stack it on top of the splash.
  bool _coldStartConsumed = false;

  void start() {
    if (_subscription != null) return;
    if (!AdPolicy.appOpenOnResume) return;

    AppStateEventNotifier.startListening();
    // .listen (not .forEach) so this can actually be cancelled.
    _subscription = AppStateEventNotifier.appStateStream.listen(_onStateChanged);
  }

  void stop() {
    _subscription?.cancel();
    _subscription = null;
    AppStateEventNotifier.stopListening();
  }

  void _onStateChanged(AppState state) {
    if (state != AppState.foreground) return;

    if (!_coldStartConsumed) {
      _coldStartConsumed = true;
      return;
    }

    // Returning from WhatsApp after a send, or from our own full-screen ad.
    if (AdService.instance.consumeAppOpenSuppression()) {
      adLog('App-open suppressed for this resume');
      return;
    }

    if (AdService.instance.isShowingFullScreenAd) return;
    if (!AdService.instance.canRequestAds) return;

    AdService.instance.appOpen.showIfAvailable();
  }
}
