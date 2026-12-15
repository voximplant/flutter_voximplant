import Foundation
import VoximplantCore

final class FlutterLogDelegate: NSObject, VILogDelegate {
  private let flutterApi: CoreLoggingFlutterApi

  init(flutterApi: CoreLoggingFlutterApi) {
    self.flutterApi = flutterApi
  }

  func didReceiveLogMessage(_ logMessage: String, logLevel: VILogLevel) {
    let record = LogRecordDto(
      level: logLevelDto(from: logLevel),
      message: logMessage,
      timestamp: Int64(Date().timeIntervalSince1970 * 1000),
      stackTrace: nil
    )
    Task { @MainActor in
      try? await flutterApi.onLogRecord(record: record)
    }
  }
}