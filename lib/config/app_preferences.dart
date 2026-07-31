import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted user settings.
///
/// [init] is awaited once in `main()`, after which every getter is synchronous
/// — so the theme and locale are already correct on the very first frame and
/// the app never flashes the wrong appearance.
class AppPreferences {
  AppPreferences._();

  static SharedPreferences? _prefs;

  static const _kThemeMode = 'pref.theme_mode';
  static const _kLocale = 'pref.locale';
  static const _kContactsSync = 'pref.contacts_sync';
  static const _kContactsDisclosure = 'pref.contacts_disclosure_shown';
  static const _kSendCount = 'pref.send_count';

  /// Sentinel meaning "follow the system" for both theme and locale.
  static const _system = 'system';

  /// Assigns unconditionally so a test can call
  /// `SharedPreferences.setMockInitialValues({})` and then re-[init] to get a
  /// clean slate.
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ── Theme ────────────────────────────────────────────────────────────

  static ThemeMode get themeMode => switch (_prefs?.getString(_kThemeMode)) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  static Future<void> setThemeMode(ThemeMode mode) async =>
      _prefs?.setString(_kThemeMode, mode.name);

  // ── Locale ───────────────────────────────────────────────────────────

  /// Null means follow the system locale.
  static Locale? get locale {
    final raw = _prefs?.getString(_kLocale);
    if (raw == null || raw == _system) return null;
    return Locale(raw);
  }

  static Future<void> setLocale(Locale? locale) async =>
      _prefs?.setString(_kLocale, locale?.languageCode ?? _system);

  // ── Contacts ─────────────────────────────────────────────────────────

  static bool get contactsSync => _prefs?.getBool(_kContactsSync) ?? false;

  static Future<void> setContactsSync(bool value) async =>
      _prefs?.setBool(_kContactsSync, value);

  /// Whether the prominent disclosure has already been shown. Play policy
  /// requires it before the system permission prompt, but only once.
  static bool get contactsDisclosureShown =>
      _prefs?.getBool(_kContactsDisclosure) ?? false;

  static Future<void> setContactsDisclosureShown(bool value) async =>
      _prefs?.setBool(_kContactsDisclosure, value);

  // ── Ad pacing ────────────────────────────────────────────────────────

  /// Monotonic count of sends, used to pace the interstitial. Persisted so the
  /// cadence survives restarts instead of resetting on every cold start.
  static int get sendCount => _prefs?.getInt(_kSendCount) ?? 0;

  static Future<int> incrementSendCount() async {
    final next = sendCount + 1;
    await _prefs?.setInt(_kSendCount, next);
    return next;
  }
}
