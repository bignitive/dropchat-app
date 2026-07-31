import 'package:flutter/material.dart';

import 'app_preferences.dart';

/// Global locale manager instance.
final LocaleManager localeManager = LocaleManager();

/// Manages the app language. Mirrors [ThemeManager] deliberately — both are
/// listened to by the same builder in `main.dart`.
class LocaleManager extends ChangeNotifier {
  /// The languages the app ships translations for.
  static const supported = [Locale('en'), Locale('id')];

  Locale? _locale;

  /// Null means follow the system locale.
  Locale? get locale => _locale;

  void hydrate() {
    _locale = AppPreferences.locale;
  }

  void setLocale(Locale? locale) {
    if (_locale?.languageCode == locale?.languageCode) return;
    _locale = locale;
    AppPreferences.setLocale(locale);
    notifyListeners();
  }
}
