import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/services.dart';

import 'logging_mappers.dart';
import 'logging_types.dart';
import 'pigeon/logging_messages.g.dart';
import 'vicore.dart';

/// Logging entry point.
final class Logging {
  Logging._() {
    unawaited(configureLogger());
  }

  static final Logging instance = Logging._();

  bool _flutterApiRegistered = false;

  final LoggingHostApi _host = LoggingHostApi();
  final StreamController<LogRecord> _recordsController =
      StreamController<LogRecord>.broadcast();

  void _ensureFlutterApiRegistered() {
    if (_flutterApiRegistered) {
      return;
    }
    CoreLoggingFlutterApi.setUp(_CoreLoggingFlutterApiHandler(this));
    _flutterApiRegistered = true;
  }

  void _ensureReady() {
    VICore.ensurePlatformRegistered();
    _ensureFlutterApiRegistered();
  }

  /// Broadcast stream of log records.
  Stream<LogRecord> get logRecords => _recordsController.stream;

  /// [LogLevel.off] disables logging.
  ///
  /// The default is [LogLevel.info].
  Future<void> configureLogger({LogLevel level = LogLevel.info}) async {
    _ensureReady();
    await _host.configureLogger(level.toDto());
  }

  /// Enables or reconfigures the file logger.
  ///
  /// [LogLevel.off] in [FileLoggerConfiguration.level] stops the file logger.
  ///
  /// Throws [FileLoggerException] when the file logger configuration fails.
  Future<void> configureFileLogger(
    FileLoggerConfiguration configuration,
  ) async {
    _ensureReady();
    try {
      await _host.configureFileLogger(configuration.toDto());
    } on PlatformException catch (error) {
      final code = _parseFileLoggerError(error.code);
      throw FileLoggerException(code, message: error.message);
    }
  }

  void _dispatchRecord(LogRecordDto dto) {
    if (_recordsController.isClosed) {
      return;
    }
    final record = dto.toPublic();
    _recordsController.add(record);
    _logToDartConsole(record);
  }

  static void _logToDartConsole(LogRecord record) {
    final stackTrace = record.stackTrace;
    developer.log(
      record.message,
      name: 'VoxSdk',
      time: record.timestamp,
      level: _developerLogLevel(record.level),
      stackTrace: stackTrace == null || stackTrace.isEmpty
          ? null
          : StackTrace.fromString(stackTrace),
    );
  }

  static int _developerLogLevel(LogLevel level) {
    return switch (level) {
      LogLevel.verbose => 500,
      LogLevel.debug => 700,
      LogLevel.info => 800,
      LogLevel.warning => 900,
      LogLevel.error => 1000,
      LogLevel.off => 2000,
    };
  }

  static FileLoggerError _parseFileLoggerError(String code) {
    return switch (code) {
      'fileOpenFailed' => FileLoggerError.fileOpenFailed,
      'invalidArguments' => FileLoggerError.invalidArguments,
      'systemSecurity' => FileLoggerError.systemSecurity,
      'platformNotSupported' => FileLoggerError.platformNotSupported,
      _ => FileLoggerError.internalError,
    };
  }
}

final class _CoreLoggingFlutterApiHandler extends CoreLoggingFlutterApi {
  _CoreLoggingFlutterApiHandler(this._logging);

  final Logging _logging;

  @override
  void onLogRecord(LogRecordDto record) {
    _logging._dispatchRecord(record);
  }
}
