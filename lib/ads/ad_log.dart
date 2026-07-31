import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Ad-layer logging.
///
/// Replaces the `print()` calls the old ad components used, which `avoid_print`
/// flags and which ship to release builds.
void adLog(String message, {Object? error}) {
  if (!kDebugMode) return;
  developer.log(message, name: 'ads', error: error);
}
