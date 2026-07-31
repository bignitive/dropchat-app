import 'package:flutter/material.dart';

import '../config/app_info.dart';
import '../l10n/generated/app_localizations.dart';

/// Version and publisher credit, shared by the splash and settings screens.
class AppFooter extends StatelessWidget {
  const AppFooter({
    super.key,
    this.onColoredBackground = false,
    this.padding = const EdgeInsets.symmetric(vertical: 16),
  });

  /// True on the splash, whose background is brand green or black regardless
  /// of theme. Both are dark enough to need the light-ink logo and light text,
  /// so the usual brightness check would pick the wrong assets there.
  final bool onColoredBackground;

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppL10n.of(context);
    final onDark = onColoredBackground || theme.brightness == Brightness.dark;

    final foreground =
        onColoredBackground
            ? Colors.white.withValues(alpha: 0.85)
            : theme.colorScheme.onSurfaceVariant;

    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppInfo.versionLabel,
            style: theme.textTheme.bodySmall?.copyWith(color: foreground),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.footerFrom,
            style: theme.textTheme.bodySmall?.copyWith(
              color: foreground.withValues(alpha: 0.8),
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 6),
          Image.asset(
            onDark
                ? 'assets/images/bignitive_logo_long_dark.png'
                : 'assets/images/bignitive_logo_long.png',
            height: 22,
            fit: BoxFit.contain,
            errorBuilder:
                (_, _, _) => Text(
                  'bignitive',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: foreground,
                    letterSpacing: 1.2,
                  ),
                ),
          ),
        ],
      ),
    );
  }
}
