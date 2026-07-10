import 'dart:async';

import 'package:dropchat/admob/consent_manager.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'home_page.dart';

/// Splash screen shown at app start.
///
/// - Center: the brand logo (square app icon from `assets/icon/icon.png`)
///           with fade + scale animation.
/// - Bottom: "from" label + organization logo (`assets/images/org_logo.png`).
///
/// While visible, it performs the real startup work (UMP consent gathering
/// and Mobile Ads SDK initialization) plus a minimum dummy loading delay so
/// the branding is always visible for a moment.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  static const _minimumSplashDuration = Duration(milliseconds: 2500);

  late final AnimationController _controller;
  late final Animation<double> _fadeIn;
  late final Animation<double> _scaleIn;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();

    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scaleIn = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _startLoading();
  }

  Future<void> _startLoading() async {
    // Run real initialization and the dummy minimum delay in parallel.
    await Future.wait([
      _initializeAds(),
      Future.delayed(_minimumSplashDuration),
    ]);

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HomePage(),
        transitionsBuilder:
            (_, animation, __, child) =>
                FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  Future<void> _initializeAds() async {
    try {
      final consentManager = ConsentManager();

      // STEP 1 — Gather consent.
      final completer = Completer<void>();
      consentManager.gatherConsent((formError) {
        if (!completer.isCompleted) completer.complete();
      });
      await completer.future;

      // STEP 2 — Only initialize ads after consent is allowed.
      final canRequestAds = await consentManager.canRequestAds();
      if (canRequestAds) {
        await MobileAds.instance.initialize();
      }
    } catch (_) {
      // Never block app startup because of ad initialization issues.
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Centered brand logo (square app icon).
            Expanded(
              child: Center(
                child: FadeTransition(
                  opacity: _fadeIn,
                  child: ScaleTransition(
                    scale: _scaleIn,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: Image.asset(
                        'assets/icon/icon.png',
                        width: 120,
                        height: 120,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (_, __, ___) => Icon(
                              Icons.chat_bubble_rounded,
                              size: 96,
                              color: colorScheme.primary,
                            ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Bottom branding: organization logo (landscape + text).
            FadeTransition(
              opacity: _fadeIn,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'from',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Image.asset(
                      'assets/images/org_logo.png',
                      height: 32,
                      fit: BoxFit.contain,
                      errorBuilder:
                          (_, __, ___) => Text(
                            'YOUR BRAND',
                            style: Theme.of(
                              context,
                            ).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                              color: colorScheme.onSurface,
                            ),
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
