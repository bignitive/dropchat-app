import 'package:flutter/material.dart';

import 'data/models/message.dart';
import 'data/models/phone_number.dart';
import 'pages/home_shell.dart';
import 'pages/message_editor_page.dart';
import 'pages/number_detail_page.dart';
import 'pages/settings_page.dart';
import 'pages/splash_page.dart';

/// Arguments for the message editor.
class MessageEditorArgs {
  const MessageEditorArgs({this.message, this.prefillNumber});

  /// Null for a new message.
  final Message? message;

  /// Pre-selects a number, used when composing from a number's detail page or
  /// resending to a known number.
  final PhoneNumber? prefillNumber;
}

/// Named routes plus typed helpers to push them.
///
/// Deliberately not `go_router`: there is no deep linking, no URL strategy and
/// no nested navigator here, so the extra dependency would buy nothing.
class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const home = '/home';
  static const settings = '/settings';
  static const messageEditor = '/message';
  static const numberDetail = '/number';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashPage());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeShell());
      case AppRoutes.settings:
        return MaterialPageRoute<bool>(builder: (_) => const SettingsPage());
      case messageEditor:
        final args = settings.arguments as MessageEditorArgs?;
        return MaterialPageRoute<bool>(
          builder: (_) => MessageEditorPage(
            message: args?.message,
            prefillNumber: args?.prefillNumber,
          ),
        );
      case numberDetail:
        final numberId = settings.arguments as int;
        return MaterialPageRoute<bool>(
          builder: (_) => NumberDetailPage(numberId: numberId),
        );
      default:
        return null;
    }
  }

  /// Opens the editor. Resolves to true when something was saved, so the
  /// caller knows to reload.
  static Future<bool?> openEditor(
    BuildContext context, {
    Message? message,
    PhoneNumber? prefillNumber,
  }) => Navigator.of(context).pushNamed<bool>(
    messageEditor,
    arguments: MessageEditorArgs(
      message: message,
      prefillNumber: prefillNumber,
    ),
  );

  static Future<bool?> openNumber(BuildContext context, int numberId) =>
      Navigator.of(context).pushNamed<bool>(numberDetail, arguments: numberId);

  /// Opens Settings. Resolves to true when a contacts sync happened, so the
  /// caller knows to reload rather than show stale contact-derived labels.
  static Future<bool?> openSettings(BuildContext context) =>
      Navigator.of(context).pushNamed<bool>(settings);
}
