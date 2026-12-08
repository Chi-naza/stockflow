import 'package:logger/logger.dart';

/// Centralized diagnostic logger wrapping `package:logger`.
class AppLogger {
  AppLogger({Logger? logger})
    : _logger =
          logger ??
          Logger(
            printer: PrettyPrinter(
              methodCount: 1,
              errorMethodCount: 5,
              lineLength: 90,
              colors: false,
              printEmojis: false,
            ),
          );

  final Logger _logger;

  void debug(String message) => _logger.d(message);

  void info(String message) => _logger.i(message);

  void warning(String message, [Object? error]) =>
      _logger.w(message, error: error);

  void error(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.e(message, error: error, stackTrace: stackTrace);
}
