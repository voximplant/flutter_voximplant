import Foundation
import VoximplantCore

#if os(iOS)
  import Flutter
#elseif os(macOS)
  import FlutterMacOS
#else
  #error("Unsupported platform.")
#endif

final class LoggingHostApiImpl: NSObject, LoggingHostApi {
  private let flutterApi: CoreLoggingFlutterApi
  private lazy var logDelegate = FlutterLogDelegate(flutterApi: flutterApi)
  private var logLevel: VILogLevel = .info

  init(binaryMessenger: FlutterBinaryMessenger) {
    flutterApi = CoreLoggingFlutterApi(binaryMessenger: binaryMessenger)
    super.init()
    applyLoggerConfiguration()
  }

  func configureLogger(level: LogLevelDto) throws {
    logLevel = viLogLevel(from: level)
    applyLoggerConfiguration()
  }

  func configureFileLogger(configuration: FileLoggerConfigurationDto) throws {
    if configuration.fileSizeLimitBytes <= 0 {
      throw PigeonError(
        code: "invalidArguments",
        message: "fileSizeLimitBytes must be positive",
        details: nil
      )
    }

    let viConfig = VIFileLoggerConfiguration(
      logLevel: viLogLevel(from: configuration.level),
      directoryURL: configuration.directoryPath.map { URL(fileURLWithPath: $0, isDirectory: true) },
      fileName: configuration.fileName ?? "voximplant.log",
      maxFileSize: fileLoggerMaxSizeMb(fromBytes: configuration.fileSizeLimitBytes)
    )

    do {
      try VICore.tryConfigureFileLogger(viConfig)
    } catch let error as VIFileLoggerError {
      throw mapFileLoggerError(error)
    } catch {
      throw PigeonError(code: "internalError", message: error.localizedDescription, details: nil)
    }
  }

  /// One `logLevel` filters both the Xcode console and `didReceiveLogMessage`.
  private func applyLoggerConfiguration() {
    VICore.configureLogger(
      logDelegate: logDelegate,
      logLevel: logLevel,
      withTimestamps: false
    )
    // Temporary debug call so Core emits a log record. Remove later.
    VIClient.shared.requestOneTimeKey(forUser: "test") { _, _ in }
  }

  private func fileLoggerMaxSizeMb(fromBytes bytes: Int64) -> UInt {
    let megabytes = max(1, min(20, Int(bytes / (1024 * 1024))))
    return UInt(megabytes)
  }

  private func mapFileLoggerError(_ error: VIFileLoggerError) -> PigeonError {
    switch error {
    case .failedToOpen:
      return PigeonError(code: "fileOpenFailed", message: error.localizedDescription, details: nil)
    case .invalidArguments:
      return PigeonError(code: "invalidArguments", message: error.localizedDescription, details: nil)
    case .permissionRequired:
      return PigeonError(code: "systemSecurity", message: error.localizedDescription, details: nil)
    @unknown default:
      return PigeonError(code: "internalError", message: error.localizedDescription, details: nil)
    }
  }
}