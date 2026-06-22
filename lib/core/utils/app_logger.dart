import 'package:logger/logger.dart';

/// Peblo's app-wide structured logger.
///
/// A thin wrapper around [Logger] that:
/// • Enforces consistent caller-tag formatting: `[TAG] message`
/// • Prevents direct `Logger` usage scattered across the codebase
/// • Makes it easy to swap to a remote logging service in production
///   (e.g. Firebase Crashlytics) without touching call sites
///
/// Usage:
/// ```dart
/// AppLogger.d('StoryController', 'startStory called');
/// AppLogger.e('TtsService', 'speak failed', error: e, stackTrace: st);
/// ```
abstract final class AppLogger {
  static final _logger = Logger(
    filter: _PebloFilter(),
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 100,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
    output: ConsoleOutput(),
  );

  static void d(String tag, String message) =>
      _logger.d('[$tag] $message');

  static void i(String tag, String message) =>
      _logger.i('[$tag] $message');

  static void w(String tag, String message, {Object? error}) =>
      _logger.w('[$tag] $message', error: error);

  static void e(
      String tag,
      String message, {
        Object? error,
        StackTrace? stackTrace,
      }) =>
      _logger.e(
        '[$tag] $message',
        error: error,
        stackTrace: stackTrace,
      );
}

/// Suppress debug logs in release mode.
class _PebloFilter extends LogFilter {
  @override
  bool shouldLog(LogEvent event) {
    // In production builds, only log warnings and above.
    // ignore: do_not_use_environment
    const isRelease = bool.fromEnvironment('dart.vm.product');
    if (isRelease) return event.level.index >= Level.warning.index;
    return true;
  }
}