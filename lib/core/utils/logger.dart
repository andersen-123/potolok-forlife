import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';

enum LogLevel {
  debug,
  info,
  warning,
  error,
}

class AppLogger {
  static const String _tag = 'PotolokForLife';
  
  static void debug(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    if (!kDebugMode) return;
    _log(LogLevel.debug, message, tag: tag, error: error, stackTrace: stackTrace);
  }
  
  static void info(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.info, message, tag: tag, error: error, stackTrace: stackTrace);
  }
  
  static void warning(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.warning, message, tag: tag, error: error, stackTrace: stackTrace);
  }
  
  static void error(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    _log(LogLevel.error, message, tag: tag, error: error, stackTrace: stackTrace);
  }
  
  static void _log(
    LogLevel level,
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    final logTag = tag ?? _tag;
    final timestamp = DateTime.now().toIso8601String();
    final levelString = level.name.toUpperCase();
    
    final logMessage = '[$timestamp] $levelString [$logTag] $message';

    // Ensure logs are visible in `flutter run` terminal on desktop.
    if (kDebugMode) {
      debugPrint(logMessage);
      if (error != null) {
        debugPrint('[$timestamp] $levelString [$logTag] error: $error');
      }
      if (stackTrace != null) {
        debugPrint('[$timestamp] $levelString [$logTag] stackTrace:\n$stackTrace');
      }
    }
    
    switch (level) {
      case LogLevel.debug:
        if (kDebugMode) {
          developer.log(logMessage, name: logTag, error: error, stackTrace: stackTrace);
        }
        break;
      case LogLevel.info:
        developer.log(logMessage, name: logTag, error: error, stackTrace: stackTrace);
        break;
      case LogLevel.warning:
        developer.log(logMessage, name: logTag, error: error, stackTrace: stackTrace);
        break;
      case LogLevel.error:
        developer.log(logMessage, name: logTag, error: error, stackTrace: stackTrace);
        break;
    }
  }
}

// Удобные расширения для логирования
extension LoggerExtension on String {
  void logDebug({String? tag}) => AppLogger.debug(this, tag: tag);
  void logInfo({String? tag}) => AppLogger.info(this, tag: tag);
  void logWarning({String? tag}) => AppLogger.warning(this, tag: tag);
  void logError({String? tag, Object? error, StackTrace? stackTrace}) => 
      AppLogger.error(this, tag: tag, error: error, stackTrace: stackTrace);
}
