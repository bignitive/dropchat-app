import 'dart:async';
import 'package:dropchat/admob/consent_manager.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'theme.dart';
import 'pages/home_page.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'dart:io';
import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize DB (your existing logic)
  if (!Platform.isAndroid && !Platform.isIOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // Lock orientation (your existing logic)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final consentManager = ConsentManager();

  /// STEP 1 — Gather consent
  await _requestConsent(consentManager);

  /// STEP 2 — Only initialize ads after consent is allowed
  bool canRequestAds = await consentManager.canRequestAds();
  if (canRequestAds) {
    await MobileAds.instance.initialize();
  }

  runApp(const MyApp());
}

Future<void> _requestConsent(ConsentManager consentManager) async {
  final completer = Completer<void>();

  consentManager.gatherConsent((formError) {
    /// The form completes here, even if dismissed or error occurred.
    /// Official docs say: continue initialization regardless.
    completer.complete();
  });

  return completer.future;
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DropChat',
      theme: appTheme,
      home: const HomePage(),
    );
  }
}
