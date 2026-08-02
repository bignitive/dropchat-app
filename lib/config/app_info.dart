import 'package:package_info_plus/package_info_plus.dart';

/// Package metadata, read once at startup.
///
/// Loaded eagerly in `main()` so the splash and settings footers can render
/// the version synchronously instead of each page doing its own async lookup
/// and briefly showing an empty string.
class AppInfo {
  AppInfo._();

  static PackageInfo? _info;

  static Future<void> load() async {
    _info = await PackageInfo.fromPlatform();
  }

  static String get appName => _info?.appName ?? 'DropChat';

  /// The running applicationId, e.g. `com.bignitive.dropchat.dev`.
  /// [AppConfig.init] derives the build flavor from this.
  static String get packageName => _info?.packageName ?? '';

  /// e.g. `1.0.4`
  static String get version => _info?.version ?? '';

  /// e.g. `7`
  static String get buildNumber => _info?.buildNumber ?? '';

  /// The footer format: `1.0.4 (7)`.
  static String get versionLabel {
    if (_info == null) return '';
    final base = '$appName $version';
    return buildNumber.isEmpty ? base : '$base ($buildNumber)';
  }
}
