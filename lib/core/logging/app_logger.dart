import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Single logging entry point. Debug builds log to the DevTools console;
/// release builds stay silent so no user data reaches device logs.
abstract final class AppLogger {
  static void info(String message) {
    if (kDebugMode) developer.log(message, name: 'app');
  }

  static void error(String message, Object error, [StackTrace? stackTrace]) {
    if (!kDebugMode) return;
    developer.log(
      message,
      name: 'app',
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
