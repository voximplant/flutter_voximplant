/// @docImport 'logging.dart';
/// @docImport 'vicore.dart';
library;

/// Minimum log severity for the Voximplant SDK logger.
///
/// The same values are used for console logging, [VICore.logging] log records,
/// and the file logger minimum level.
enum LogLevel {
  /// Disables console output and log record delivery on platforms that honor off.
  off,

  /// Error messages only.
  error,

  /// Warning and error messages.
  warning,

  /// Informational messages and above.
  info,

  /// Debug messages and above.
  debug,

  /// All messages, including verbose diagnostic output.
  verbose,
}

/// SDK log entry from the native logger.
///
/// Instances are emitted on [Logging.logRecords].
class LogRecord {
  /// Creates a log record.
  LogRecord({
    required this.level,
    required this.message,
    required this.timestamp,
    this.stackTrace,
  });

  /// Severity of this entry.
  final LogLevel level;

  /// Message text formatted by the native SDK.
  final String message;

  /// Time assigned by the native logger.
  final DateTime timestamp;

  /// Stack trace when the Android SDK logs with an exception.
  final String? stackTrace;
}

/// Configuration for the SDK file logger.
///
/// When [directoryPath] is `` `null` ``, the native SDK chooses the directory.
///
/// When [fileName] is `` `null` ``, the plugin uses `voximplant.log`.
///
/// [fileSizeLimitBytes] defaults to `2097152`.
///
/// [level] defaults to [LogLevel.info].
class FileLoggerConfiguration {
  /// Creates a file logger configuration.
  FileLoggerConfiguration({
    this.directoryPath,
    this.fileName,
    this.fileSizeLimitBytes = 2097152,
    this.level = LogLevel.info,
  });

  /// Directory that contains the log file, or `` `null` `` for the native
  /// default directory.
  final String? directoryPath;

  /// Log file name, or `` `null` `` to use `voximplant.log`.
  final String? fileName;

  /// Maximum log file size in bytes.
  final int fileSizeLimitBytes;

  /// Minimum severity of messages written to the file.
  final LogLevel level;
}

/// Error code for a failed file logger configuration.
enum FileLoggerError {
  /// The log file could not be opened or created.
  fileOpenFailed,

  /// One or more configuration fields are invalid.
  invalidArguments,

  /// The platform denied access to the chosen path.
  systemSecurity,

  /// An internal platform error occurred.
  internalError,

  /// The file logger is not supported on this platform.
  platformNotSupported,
}

/// Exception thrown when file logger configuration fails.
///
/// See [Logging.configureFileLogger].
class FileLoggerException implements Exception {
  /// Creates an exception with [code] and an optional [message] from the
  /// platform.
  FileLoggerException(this.code, {this.message});

  /// Classified failure reason.
  final FileLoggerError code;

  /// Platform error text when available.
  final String? message;

  @override
  String toString() =>
      'FileLoggerException($code${message != null ? ': $message' : ''})';
}
