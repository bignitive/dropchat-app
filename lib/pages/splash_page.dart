import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ads/ad_service.dart';
import '../routes.dart';
import '../theme.dart';
import '../widgets/app_footer.dart';

/// Brand screen shown at launch.
///
/// Runs the real startup work — UMP consent then Mobile Ads init — alongside a
/// minimum display time, so the branding is always visible for a beat and the
/// app never waits longer than it has to.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  static const _minimumSplashDuration = Duration(milliseconds: 2000);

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
    await Future.wait([
      // Never throws and is internally time-boxed, so a slow consent form
      // cannot strand the user on the splash.
      AdService.instance.initialize(),
      Future<void>.delayed(_minimumSplashDuration),
    ]);

    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Brand green in light, black in dark. Both are dark enough that the
    // status bar icons must be light in either case.
    final background = context.semantics.splashBackground;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: background,
      ),
      child: Scaffold(
        backgroundColor: background,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: FadeTransition(
                    opacity: _fadeIn,
                    child: ScaleTransition(
                      scale: _scaleIn,
                      child: Image.asset(
                        'assets/icon/foreground.png',
                        width: 240,
                        height: 240,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.chat_bubble_rounded,
                          size: 144,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              FadeTransition(
                opacity: _fadeIn,
                child: const AppFooter(
                  onColoredBackground: true,
                  padding: EdgeInsets.only(bottom: 28),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
