import 'package:flutter/material.dart';

import 'app_preferences.dart';

/// Global theme manager instance.
final ThemeManager themeManager = ThemeManager();

/// Manages the current theme mode (light / dark / system).
class ThemeManager extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;

  /// Loads the saved mode. Call once after [AppPreferences.init] and before
  /// the first frame, so the app opens in the theme the user last chose.
  void hydrate() {
    _mode = AppPreferences.themeMode;
  }

  void setMode(ThemeMode mode) {
    if (_mode == mode) return;
    _mode = mode;
    // Fire and forget: the in-memory value is what drives this frame, and a
    // failed disk write should not block the UI from updating.
    AppPreferences.setThemeMode(mode);
    notifyListeners();
  }
}
