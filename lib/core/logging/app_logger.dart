import 'dart:developer' as developer;

enum LogLevel { debug, info, warning, error }

class AppLogger {
  static LogLevel _minLevel = LogLevel.info;
  static bool _debugOverlay = false;

  static bool get debugOverlay => _debugOverlay;

  static void configure({LogLevel minLevel = LogLevel.info, bool debugOverlay = false}) {
    _minLevel = minLevel;
    _debugOverlay = debugOverlay;
  }

  static void debug(String tag, String message) => _log(LogLevel.debug, tag, message);
  static void info(String tag, String message) => _log(LogLevel.info, tag, message);
  static void warning(String tag, String message) => _log(LogLevel.warning, tag, message);
  static void error(String tag, String message, [Object? error, StackTrace? stack]) {
    _log(LogLevel.error, tag, message);
    if (error != null) {
      developer.log('Error: $error', name: tag, error: error, stackTrace: stack);
    }
  }

  static void _log(LogLevel level, String tag, String message) {
    if (level.index < _minLevel.index) return;
    final prefix = level.name.toUpperCase().padRight(7);
    final logLine = '[$prefix] [$tag] $message';
    developer.log(logLine, name: 'kidGlobe');
  }
}
