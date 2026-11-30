import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Tiny structured logger. Never use `print` in feature code; use `log`.
/// In release builds, debug/info are dropped and only warnings/errors emit.
enum LogLevel { debug, info, warning, error }

abstract final class Log {
  static void d(String message, {String? tag}) =>
      _emit(LogLevel.debug, message, tag);
  static void i(String message, {String? tag}) =>
      _emit(LogLevel.info, message, tag);
  static void w(String message, {String? tag, Object? error}) =>
      _emit(LogLevel.warning, message, tag, error);
  static void e(
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) => _emit(LogLevel.error, message, tag, error, stackTrace);

  static void _emit(
    LogLevel level,
    String message,
    String? tag, [
    Object? error,
    StackTrace? stackTrace,
  ]) {
    final dropInRelease = level == LogLevel.debug || level == LogLevel.info;
    if (kReleaseMode && dropInRelease) return;

    developer.log(
      message,
      name: tag ?? 'app',
      level: switch (level) {
        LogLevel.debug => 500,
        LogLevel.info => 800,
        LogLevel.warning => 900,
        LogLevel.error => 1000,
      },
      error: error,
      stackTrace: stackTrace,
    );

    // In debug, also surface warnings/errors through debugPrint so they reach
    // `adb logcat` (developer.log only reaches the attached VM service). This
    // makes QA error sweeps catch issues that never surface visually.
    if (kDebugMode && (level == LogLevel.warning || level == LogLevel.error)) {
      debugPrint('[${tag ?? 'app'}] $message${error == null ? '' : ' :: $error'}');
    }
  }
}
