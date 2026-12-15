import 'logging_types.dart';
import 'pigeon/logging_messages.g.dart';

extension LogLevelDtoMapper on LogLevelDto {
  LogLevel toPublic() {
    return switch (this) {
      LogLevelDto.off => LogLevel.off,
      LogLevelDto.error => LogLevel.error,
      LogLevelDto.warning => LogLevel.warning,
      LogLevelDto.info => LogLevel.info,
      LogLevelDto.debug => LogLevel.debug,
      LogLevelDto.verbose => LogLevel.verbose,
    };
  }
}

extension LogLevelMapper on LogLevel {
  LogLevelDto toDto() {
    return switch (this) {
      LogLevel.off => LogLevelDto.off,
      LogLevel.error => LogLevelDto.error,
      LogLevel.warning => LogLevelDto.warning,
      LogLevel.info => LogLevelDto.info,
      LogLevel.debug => LogLevelDto.debug,
      LogLevel.verbose => LogLevelDto.verbose,
    };
  }
}

extension LogRecordDtoMapper on LogRecordDto {
  LogRecord toPublic() {
    return LogRecord(
      level: level.toPublic(),
      message: message,
      timestamp: DateTime.fromMillisecondsSinceEpoch(timestamp, isUtc: true),
      stackTrace: stackTrace,
    );
  }
}

extension FileLoggerConfigurationMapper on FileLoggerConfiguration {
  FileLoggerConfigurationDto toDto() {
    return FileLoggerConfigurationDto(
      directoryPath: directoryPath,
      fileName: fileName,
      fileSizeLimitBytes: fileSizeLimitBytes,
      level: level.toDto(),
    );
  }
}
