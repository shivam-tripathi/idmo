import 'package:logger/logger.dart';

/// Centralized logger for the application
class AppLogger {
  static final Logger _logger = Logger(
    printer: SimplePrinter(
      colors: true,
      printTime: true,
    ),
  );

  /// Log a message at the verbose level
  static void v(String message) => _logger.v(message);

  /// Log a message at the debug level
  static void d(String message) => _logger.d(message);

  /// Log a message at the info level
  static void i(String message) => _logger.i(message);

  /// Log a message at the warning level
  static void w(String message) => _logger.w(message);

  /// Log a message at the error level
  static void e(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }

  /// Log a message at the wtf level
  static void wtf(String message) => _logger.f(message);
}
