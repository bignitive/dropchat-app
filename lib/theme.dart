import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Brand colors.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF3DC579); // original green
  static const Color primaryDark = Color(0xFF2FA863); // derived darker
  static const Color surfaceTint = Color(0xFFF7F9F8);

  /// WhatsApp-ish neutrals, used only on light surfaces.
  static const Color ink = Color(0xFF111B21);
  static const Color inkMuted = Color(0xFF3B4A54);
  static const Color inkFaint = Color(0xFF667781);
  static const Color inkIcon = Color(0xFF54656F);
  static const Color fieldFill = Color(0xFFF0F2F5);
  static const Color hairline = Color(0xFFD1D7DB);
  static const Color snackSurface = Color(0xFF1F2C34);
}

/// Colors the Material scheme has no slot for.
///
/// Read with `Theme.of(context).extension<AppSemantics>()!`, or the
/// [AppSemanticsX] shorthand on [BuildContext].
@immutable
class AppSemantics extends ThemeExtension<AppSemantics> {
  /// Splash background — brand green in light, black in dark.
  final Color splashBackground;

  /// Chat-bubble preview in the message editor.
  final Color bubbleBackground;
  final Color bubbleForeground;

  /// Dashed outline on the tap-to-create empty state.
  final Color dashedBorder;

  /// Hint text inside the preview bubble, which sits on its own background
  /// and so cannot use onSurfaceVariant.
  final Color placeholderText;

  const AppSemantics({
    required this.splashBackground,
    required this.bubbleBackground,
    required this.bubbleForeground,
    required this.dashedBorder,
    required this.placeholderText,
  });

  @override
  AppSemantics copyWith({
    Color? splashBackground,
    Color? bubbleBackground,
    Color? bubbleForeground,
    Color? dashedBorder,
    Color? placeholderText,
  }) => AppSemantics(
    splashBackground: splashBackground ?? this.splashBackground,
    bubbleBackground: bubbleBackground ?? this.bubbleBackground,
    bubbleForeground: bubbleForeground ?? this.bubbleForeground,
    dashedBorder: dashedBorder ?? this.dashedBorder,
    placeholderText: placeholderText ?? this.placeholderText,
  );

  @override
  AppSemantics lerp(ThemeExtension<AppSemantics>? other, double t) {
    if (other is! AppSemantics) return this;
    return AppSemantics(
      splashBackground:
          Color.lerp(splashBackground, other.splashBackground, t)!,
      bubbleBackground:
          Color.lerp(bubbleBackground, other.bubbleBackground, t)!,
      bubbleForeground:
          Color.lerp(bubbleForeground, other.bubbleForeground, t)!,
      dashedBorder: Color.lerp(dashedBorder, other.dashedBorder, t)!,
      placeholderText: Color.lerp(placeholderText, other.placeholderText, t)!,
    );
  }
}

extension AppSemanticsX on BuildContext {
  AppSemantics get semantics => Theme.of(this).extension<AppSemantics>()!;
}

ColorScheme _buildColorScheme(Brightness brightness) {
  return ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: brightness,
    primary: AppColors.primary,
  );
}

ThemeData _commonTheme(ColorScheme cs) {
  final isLight = cs.brightness == Brightness.light;

  // Strong/secondary/faint text, resolved once instead of branching at each
  // of the dozen places that need them.
  final onSurfaceStrong = isLight ? AppColors.ink : cs.onSurface;
  final onSurfaceMuted = isLight ? AppColors.inkMuted : cs.onSurfaceVariant;
  final onSurfaceFaint = isLight ? AppColors.inkFaint : cs.onSurfaceVariant;
  final elevatedSurface = isLight ? Colors.white : cs.surfaceContainerLow;

  return ThemeData(
    useMaterial3: true,
    fontFamily: 'HelveticaNeue',
    colorScheme: cs,
    scaffoldBackgroundColor: isLight ? AppColors.surfaceTint : cs.surface,
    splashFactory: InkSparkle.splashFactory,
    visualDensity: VisualDensity.adaptivePlatformDensity,

    extensions: [
      AppSemantics(
        splashBackground: isLight ? AppColors.primary : Colors.black,
        bubbleBackground:
            isLight
                ? AppColors.primary.withValues(alpha: 0.14)
                : cs.primaryContainer.withValues(alpha: 0.30),
        bubbleForeground: onSurfaceStrong,
        dashedBorder: isLight ? AppColors.hairline : cs.outlineVariant,
        placeholderText: onSurfaceFaint,
      ),
    ],

    appBarTheme: AppBarTheme(
      backgroundColor: isLight ? AppColors.surfaceTint : cs.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'HelveticaNeue',
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: onSurfaceStrong,
        letterSpacing: -0.3,
      ),
      iconTheme: IconThemeData(color: onSurfaceStrong),
      systemOverlayStyle: (isLight
              ? SystemUiOverlayStyle.dark
              : SystemUiOverlayStyle.light)
          .copyWith(statusBarColor: Colors.transparent),
    ),

    cardTheme: CardThemeData(
      color: elevatedSurface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 0,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: elevatedSurface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      titleTextStyle: TextStyle(
        fontFamily: 'HelveticaNeue',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: onSurfaceStrong,
      ),
    ),

    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: elevatedSurface,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: elevatedSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      showDragHandle: true,
      dragHandleColor: isLight ? AppColors.hairline : cs.onSurfaceVariant,
      clipBehavior: Clip.antiAlias,
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isLight ? AppColors.fieldFill : cs.surfaceContainerHighest,
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
      ),
      labelStyle: TextStyle(
        fontSize: 14,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: cs.onSurfaceVariant,
      ),
      floatingLabelStyle: TextStyle(
        fontSize: 14,
        height: 1.5,
        fontWeight: FontWeight.w500,
        color: isLight ? AppColors.primaryDark : AppColors.primary,
      ),
      hintStyle: TextStyle(
        fontSize: 14,
        color: cs.onSurfaceVariant.withValues(alpha: 0.6),
        fontWeight: FontWeight.w400,
      ),
    ),

    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: cs.onPrimary,
      elevation: 2,
      highlightElevation: 4,
      extendedTextStyle: const TextStyle(
        fontFamily: 'HelveticaNeue',
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: cs.onPrimary,
        minimumSize: const Size(64, 48),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(
          fontFamily: 'HelveticaNeue',
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: isLight ? AppColors.primaryDark : AppColors.primary,
        minimumSize: const Size(64, 48),
        side: BorderSide(color: cs.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(
          fontFamily: 'HelveticaNeue',
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: cs.onSurfaceVariant,
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(
          fontFamily: 'HelveticaNeue',
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: isLight ? AppColors.inkIcon : cs.onSurfaceVariant,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),

    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: elevatedSurface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.primary.withValues(alpha: isLight ? 0.16 : 0.24),
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      elevation: 0,
      height: 64,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: 'HelveticaNeue',
          fontSize: 12,
          fontWeight:
              states.contains(WidgetState.selected)
                  ? FontWeight.w700
                  : FontWeight.w500,
          color:
              states.contains(WidgetState.selected)
                  ? (isLight ? AppColors.primaryDark : AppColors.primary)
                  : onSurfaceFaint,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 24,
          color:
              states.contains(WidgetState.selected)
                  ? (isLight ? AppColors.primaryDark : AppColors.primary)
                  : onSurfaceFaint,
        ),
      ),
    ),

    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        side: WidgetStatePropertyAll(BorderSide(color: cs.outlineVariant)),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected)
                  ? AppColors.primary.withValues(alpha: isLight ? 0.16 : 0.24)
                  : Colors.transparent,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected)
                  ? (isLight ? AppColors.primaryDark : AppColors.primary)
                  : cs.onSurfaceVariant,
        ),
      ),
    ),

    chipTheme: ChipThemeData(
      backgroundColor: AppColors.primary.withValues(alpha: isLight ? 0.14 : 0.22),
      side: BorderSide.none,
      labelStyle: TextStyle(
        fontFamily: 'HelveticaNeue',
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: isLight ? AppColors.primaryDark : AppColors.primary,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    ),

    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? cs.onPrimary : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? AppColors.primary : null,
      ),
    ),

    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected)
                ? AppColors.primary
                : Colors.transparent,
      ),
      checkColor: WidgetStatePropertyAll(cs.onPrimary),
      side: BorderSide(color: cs.outlineVariant, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),

    popupMenuTheme: PopupMenuThemeData(
      color: elevatedSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: TextStyle(
        fontFamily: 'HelveticaNeue',
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: onSurfaceStrong,
      ),
    ),

    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor:
          isLight ? AppColors.snackSurface : cs.surfaceContainerHighest,
      contentTextStyle: TextStyle(
        fontFamily: 'HelveticaNeue',
        fontSize: 14,
        color: isLight ? Colors.white : cs.onSurface,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),

    listTileTheme: ListTileThemeData(
      iconColor: isLight ? AppColors.inkIcon : cs.onSurfaceVariant,
      titleTextStyle: TextStyle(
        fontFamily: 'HelveticaNeue',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: onSurfaceStrong,
      ),
      subtitleTextStyle: TextStyle(
        fontFamily: 'HelveticaNeue',
        fontSize: 13,
        height: 1.35,
        color: onSurfaceFaint,
      ),
    ),

    dividerTheme: DividerThemeData(
      color: cs.outlineVariant,
      thickness: 1,
      space: 1,
    ),

    textTheme: TextTheme(
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: onSurfaceStrong,
        letterSpacing: -0.3,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: onSurfaceStrong,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: onSurfaceStrong,
      ),
      bodyLarge: TextStyle(fontSize: 16, height: 1.45, color: onSurfaceStrong),
      bodyMedium: TextStyle(fontSize: 14, height: 1.45, color: onSurfaceMuted),
      bodySmall: TextStyle(fontSize: 12, height: 1.4, color: onSurfaceFaint),
    ),
  );
}

final ThemeData lightTheme = _commonTheme(_buildColorScheme(Brightness.light));

final ThemeData darkTheme = _commonTheme(_buildColorScheme(Brightness.dark));
