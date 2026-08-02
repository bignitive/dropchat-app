import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'config/app_info.dart';
import 'config/app_preferences.dart';
import 'config/flavor_config.dart';
import 'config/locale_manager.dart';
import 'config/theme_manager.dart';
import 'l10n/generated/app_localizations.dart';
import 'routes.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!Platform.isAndroid && !Platform.isIOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // Loaded before the first frame so the app opens in the theme and language
  // the user last chose, with no flash of the wrong appearance.
  await AppPreferences.init();
  themeManager.hydrate();
  localeManager.hydrate();
  await AppInfo.load();

  // Must follow AppInfo.load: the flavor is read off the applicationId, which
  // is what decides between test and live ad units. Nothing requests an ad
  // before this point — AdService starts on the splash, one frame later.
  AppConfig.init(AppInfo.packageName);

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const DropChatApp());
}

class DropChatApp extends StatelessWidget {
  const DropChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([themeManager, localeManager]),
      builder: (context, _) {
        return MaterialApp(
          title: AppConfig.isDev ? 'DropChat Dev' : 'DropChat',
          debugShowCheckedModeBanner: false,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: themeManager.mode,
          locale: localeManager.locale,
          localizationsDelegates: const [
            AppL10n.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppL10n.supportedLocales,
          initialRoute: AppRoutes.splash,
          onGenerateRoute: AppRoutes.onGenerateRoute,
        );
      },
    );
  }
}
