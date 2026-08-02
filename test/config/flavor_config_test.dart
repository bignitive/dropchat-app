import 'package:dropchat/config/flavor_config.dart';
import 'package:flutter_test/flutter_test.dart';

/// The flavor decides whether the app serves Google test ad units or live
/// ones, so getting it wrong is either zero revenue or an AdMob violation.
void main() {
  tearDown(AppConfig.resetForTest);

  group('flavorForPackage', () {
    test('the published applicationId is the prod flavor', () {
      expect(
        AppConfig.flavorForPackage('com.bignitive.dropchat'),
        Flavor.prod,
      );
    });

    test('the .dev suffix from the dev product flavor is the dev flavor', () {
      expect(
        AppConfig.flavorForPackage('com.bignitive.dropchat.dev'),
        Flavor.dev,
      );
    });

    test('only a trailing .dev counts, not one in the middle', () {
      // A package that merely contains "dev" must not be mistaken for a dev
      // build and downgraded to test ads.
      expect(AppConfig.flavorForPackage('com.dev.dropchat'), Flavor.prod);
      expect(AppConfig.flavorForPackage('com.bignitive.developer'), Flavor.prod);
    });

    test('an empty package name falls back to prod rather than crashing', () {
      expect(AppConfig.flavorForPackage(''), Flavor.prod);
    });
  });

  group('init', () {
    test('a prod build serves the live ad units', () {
      AppConfig.init('com.bignitive.dropchat');

      expect(AppConfig.isProd, isTrue);
      expect(AppConfig.isDev, isFalse);
      for (final id in [
        AppConfig.bannerAdUnitId,
        AppConfig.interstitialAdUnitId,
        AppConfig.nativeAdUnitId,
        AppConfig.appOpenAdUnitId,
        AppConfig.rewardedAdUnitId,
      ]) {
        expect(
          id,
          startsWith('ca-app-pub-1845043123767881/'),
          reason: 'prod must not serve a Google test unit',
        );
      }
    });

    test('a dev build serves the Google test ad units', () {
      AppConfig.init('com.bignitive.dropchat.dev');

      expect(AppConfig.isDev, isTrue);
      for (final id in [
        AppConfig.bannerAdUnitId,
        AppConfig.interstitialAdUnitId,
        AppConfig.nativeAdUnitId,
        AppConfig.appOpenAdUnitId,
        AppConfig.rewardedAdUnitId,
      ]) {
        expect(
          id,
          startsWith('ca-app-pub-3940256099942544/'),
          reason: 'dev must never serve a live unit',
        );
      }
    });

    test('re-initialising switches every ad unit together', () {
      AppConfig.init('com.bignitive.dropchat');
      final live = AppConfig.nativeAdUnitId;

      AppConfig.init('com.bignitive.dropchat.dev');
      expect(AppConfig.nativeAdUnitId, isNot(live));
    });
  });

  test('before init the app is treated as dev, never as production', () {
    // Reading an ad id too early should cost an impression, not risk serving
    // a live ad from a build we have not identified.
    expect(AppConfig.flavor, Flavor.dev);
    expect(
      AppConfig.bannerAdUnitId,
      startsWith('ca-app-pub-3940256099942544/'),
    );
  });
}
