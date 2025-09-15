import 'package:flutter/material.dart';

final ThemeData appTheme = ThemeData(
  useMaterial3: true,
  fontFamily: 'HelveticaNeue',
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF3DC579), // WhatsApp green
    brightness: Brightness.light,
    surface: Colors.white,
  ),
  cardTheme: CardTheme(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    elevation: 1,
    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  ),
  dialogTheme: DialogTheme(
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16), // 👈 custom radius
    ),
    insetPadding: const EdgeInsets.symmetric(
      horizontal: 12, // reduces side padding → wider dialogs
      vertical: 24,
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.grey.shade300),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.grey.shade300),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.grey.shade500, width: 1.2),
    ),
    labelStyle: TextStyle(
      fontSize: 14,
      height: 1.5,
      fontWeight: FontWeight.w400,
      color: Colors.grey.shade600, // subtle, matches Notion placeholders
    ),
    floatingLabelStyle: TextStyle(
      fontSize: 14,
      height: 1.5,
      fontWeight: FontWeight.w500,
      color: Colors.grey.shade800, // darker when floating
    ),
  ),

  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: Color(0xFF3DC579),
    foregroundColor: Colors.white,
    shape: CircleBorder(),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(backgroundColor: Color(0xFFB3E9D2)),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(backgroundColor: Color(0xFF3DC579)),
  ),
);
