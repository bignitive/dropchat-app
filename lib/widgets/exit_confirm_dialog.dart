import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../ads/ad_policy.dart';
import '../ads/dialog_native_ad_widget.dart';
import '../config/flavor_config.dart';
import '../l10n/generated/app_localizations.dart';

/// Asks whether to leave the app.
///
/// Shown only from the root route, when there is nothing left to pop.
Future<bool?> showExitConfirmDialog(BuildContext context) {
  final l10n = AppL10n.of(context);

  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      // DO NOT use scrollable: true here — it breaks PlatformView height allocation.
      title: Text(l10n.exitTitle),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.exitBody),
              if (AdPolicy.nativeOnExitDialog) ...[
                const SizedBox(height: 16),
                _DeferredNativeAd(
                  adUnitId: AppConfig.nativeAdUnitId,
                  templateType: TemplateType.medium,
                ),
                SizedBox(height: AdPolicy.exitDialogAdButtonGap),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.exitConfirm),
        ),
      ],
    ),
  );
}

/// Holds off mounting the native ad's platform view until the dialog's entry
/// transition has finished.
///
/// A platform view attaching mid-[FadeTransition]/[ScaleTransition] — the
/// dialog's default entrance — occasionally leaves the Android hybrid
/// composition surface uncomposited, which reads as the whole dialog
/// rendering blank rather than just a missing ad. Waiting for the route's
/// animation to complete before building the real [DialogNativeAdWidget] avoids
/// that race.
class _DeferredNativeAd extends StatefulWidget {
  const _DeferredNativeAd({required this.adUnitId, required this.templateType});

  final String adUnitId;
  final TemplateType templateType;

  @override
  State<_DeferredNativeAd> createState() => _DeferredNativeAdState();
}

class _DeferredNativeAdState extends State<_DeferredNativeAd> {
  Animation<double>? _routeAnimation;
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_routeAnimation != null) return; // Already listening.

    final animation = ModalRoute.of(context)?.animation;
    if (animation == null || animation.status == AnimationStatus.completed) {
      _markReady();
      return;
    }

    _routeAnimation = animation;
    animation.addStatusListener(_onRouteStatusChanged);
  }

  void _onRouteStatusChanged(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _routeAnimation?.removeStatusListener(_onRouteStatusChanged);
    _markReady();
  }

  void _markReady() {
    if (_ready) return;
    // One more frame past "completed" so the transition's last frame has
    // actually been composited before the platform view joins the surface.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _routeAnimation?.removeStatusListener(_onRouteStatusChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const SizedBox.shrink();
    return DialogNativeAdWidget(
      adUnitId: widget.adUnitId,
      templateType: widget.templateType,
    );
  }
}
