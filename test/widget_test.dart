import 'package:dropchat/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('theme', () {
    test('both brightnesses carry the AppSemantics extension', () {
      // Every screen reads this via context.semantics and would throw on a
      // null assertion if a theme were built without it.
      for (final theme in [lightTheme, darkTheme]) {
        expect(theme.extension<AppSemantics>(), isNotNull);
      }
    });

    test('the splash background differs per brightness', () {
      expect(
        lightTheme.extension<AppSemantics>()!.splashBackground,
        AppColors.primary,
      );
      expect(
        darkTheme.extension<AppSemantics>()!.splashBackground,
        Colors.black,
      );
    });

    test('body text contrasts with the surface it sits on', () {
      for (final theme in [lightTheme, darkTheme]) {
        final textColor = theme.textTheme.bodyLarge!.color!;
        final surface = theme.colorScheme.surface;
        expect(
          (textColor.computeLuminance() - surface.computeLuminance()).abs(),
          greaterThan(0.3),
          reason: '${theme.brightness} body text is too close to the surface',
        );
      }
    });

    test('the preview bubble foreground contrasts with its background', () {
      // Regression guard: the old editor hardcoded a near-black bubble
      // foreground, which was invisible in dark mode.
      for (final theme in [lightTheme, darkTheme]) {
        final semantics = theme.extension<AppSemantics>()!;
        final onSurface = theme.colorScheme.surface;
        // The bubble is translucent, so compare against what shows through.
        final effective = Color.alphaBlend(
          semantics.bubbleBackground,
          onSurface,
        );
        expect(
          (semantics.bubbleForeground.computeLuminance() -
                  effective.computeLuminance())
              .abs(),
          greaterThan(0.3),
          reason: '${theme.brightness} bubble text is unreadable',
        );
      }
    });
  });

  testWidgets('a themed scaffold renders in both brightnesses', (tester) async {
    for (final theme in [lightTheme, darkTheme]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(body: Center(child: Text('DropChat'))),
        ),
      );
      expect(find.text('DropChat'), findsOneWidget);
    }
  });
}
