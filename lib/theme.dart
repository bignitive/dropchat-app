import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Brand colors.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF3DC579);       // original green
  static const Color primaryDark = Color(0xFF2FA863);    // derived darker
  static const Color surfaceTint = Color(0xFFF7F9F8);
}

final ColorScheme _colorScheme = ColorScheme.fromSeed(
  seedColor: AppColors.primary,
  brightness: Brightness.light,
  primary: AppColors.primary,
  surface: Colors.white,
);

final ThemeData appTheme = ThemeData(
  useMaterial3: true,
  fontFamily: 'HelveticaNeue',
  colorScheme: _colorScheme,
  scaffoldBackgroundColor: AppColors.surfaceTint,
  splashFactory: InkSparkle.splashFactory,
  visualDensity: VisualDensity.adaptivePlatformDensity,

  // ── App bar: clean, flat, large title feel ────────────────────────────
  appBarTheme: AppBarTheme(
    backgroundColor: AppColors.surfaceTint,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0.5,
    centerTitle: false,
    titleTextStyle: const TextStyle(
      fontFamily: 'HelveticaNeue',
      fontSize: 24,
      fontWeight: FontWeight.w700,
      color: Color(0xFF111B21),
      letterSpacing: -0.3,
    ),
    iconTheme: const IconThemeData(color: Color(0xFF111B21)),
    systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
      statusBarColor: Colors.transparent,
    ),
  ),

  // ── Cards: soft, rounded, borderless with subtle shadow ──────────────
  cardTheme: CardThemeData(
    color: Colors.white,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    elevation: 0,
    shadowColor: Colors.black.withValues(alpha: 0.06),
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
  ),

  // ── Dialogs ───────────────────────────────────────────────────────────
  dialogTheme: DialogThemeData(
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
    titleTextStyle: const TextStyle(
      fontFamily: 'HelveticaNeue',
      fontSize: 20,
      fontWeight: FontWeight.w700,
      color: Color(0xFF111B21),
    ),
  ),

  // ── Bottom sheets: modern modal style ─────────────────────────────────
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    modalBackgroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    showDragHandle: true,
    dragHandleColor: Color(0xFFD1D7DB),
    clipBehavior: Clip.antiAlias,
  ),

  // ── Inputs: filled, soft rounded (modern style) ────────────────────────
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xFFF0F2F5),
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
      color: Colors.grey.shade600,
    ),
    floatingLabelStyle: const TextStyle(
      fontSize: 14,
      height: 1.5,
      fontWeight: FontWeight.w500,
      color: AppColors.primaryDark,
    ),
    hintStyle: TextStyle(
      fontSize: 14,
      color: Colors.grey.shade500,
      fontWeight: FontWeight.w400,
    ),
  ),

  // ── FAB ───────────────────────────────────────────────────────────────
  floatingActionButtonTheme: FloatingActionButtonThemeData(
    backgroundColor: AppColors.primary,
    foregroundColor: Colors.white,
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

  // ── Buttons ───────────────────────────────────────────────────────────
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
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
      foregroundColor: AppColors.primaryDark,
      minimumSize: const Size(64, 48),
      side: BorderSide(color: Colors.grey.shade300),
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
      foregroundColor: Colors.grey.shade700,
      minimumSize: const Size(64, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(
        fontFamily: 'HelveticaNeue',
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),

  // ── Popup menus ───────────────────────────────────────────────────────
  popupMenuTheme: PopupMenuThemeData(
    color: Colors.white,
    surfaceTintColor: Colors.transparent,
    elevation: 8,
    shadowColor: Colors.black.withValues(alpha: 0.15),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    textStyle: const TextStyle(
      fontFamily: 'HelveticaNeue',
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: Color(0xFF111B21),
    ),
  ),

  // ── Snackbars ─────────────────────────────────────────────────────────
  snackBarTheme: SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    backgroundColor: const Color(0xFF1F2C34),
    contentTextStyle: const TextStyle(
      fontFamily: 'HelveticaNeue',
      fontSize: 14,
      color: Colors.white,
    ),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  ),

  // ── List tiles ────────────────────────────────────────────────────────
  listTileTheme: const ListTileThemeData(
    iconColor: Color(0xFF54656F),
  ),

  dividerTheme: DividerThemeData(
    color: Colors.grey.shade200,
    thickness: 1,
    space: 1,
  ),

  // ── Typography ────────────────────────────────────────────────────────
  textTheme: const TextTheme(
    headlineSmall: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: Color(0xFF111B21),
      letterSpacing: -0.3,
    ),
    titleLarge: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: Color(0xFF111B21),
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: Color(0xFF111B21),
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      height: 1.45,
      color: Color(0xFF111B21),
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      height: 1.45,
      color: Color(0xFF3B4A54),
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      height: 1.4,
      color: Color(0xFF667781),
    ),
  ),
);