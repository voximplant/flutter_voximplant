import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/pigeon/logging_messages.g.dart',
    dartPackageName: 'flutter_voximplant_core',
    kotlinOut:
        '../flutter_voximplant_android/android/src/main/kotlin/com/voximplant/flutter_voximplant_android/LoggingMessages.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'com.voximplant.flutter_voximplant_android',
      includeErrorClass: false,
    ),
    swiftOptions: SwiftOptions(includeErrorClass: false),
    swiftOut:
        '../flutter_voximplant_darwin/darwin/flutter_voximplant_darwin/Sources/flutter_voximplant_darwin/LoggingMessages.g.swift',
  ),
)
enum LogLevelDto { off, error, warning, info, debug, verbose }

enum FileLoggerErrorDto {
  fileOpenFailed,
  invalidArguments,
  systemSecurity,
  internalError,
  platformNotSupported,
}

class LogRecordDto {
  LogRecordDto({
    required this.level,
    required this.message,
    required this.timestamp,
    this.stackTrace,
  });

  LogLevelDto level;
  String message;
  int timestamp;
  String? stackTrace;
}

class FileLoggerConfigurationDto {
  FileLoggerConfigurationDto({
    this.directoryPath,
    this.fileName,
    this.fileSizeLimitBytes = 2097152,
    required this.level,
  });

  /// `null` — Android: application files dir; iOS/macOS: Application Support.
  String? directoryPath;

  /// `null` — native glue uses `voximplant.log`.
  String? fileName;
  int fileSizeLimitBytes;
  LogLevelDto level;
}

@HostApi()
abstract class LoggingHostApi {
  void configureLogger(LogLevelDto level);

  void configureFileLogger(FileLoggerConfigurationDto configuration);
}

@FlutterApi()
abstract class CoreLoggingFlutterApi {
  void onLogRecord(LogRecordDto record);
}
