import Foundation
import VoximplantCore

func viLogLevel(from dto: LogLevelDto) -> VILogLevel {
  switch dto {
  case .off: return .disabled
  case .error: return .error
  case .warning: return .warning
  case .info: return .info
  case .debug: return .debug
  case .verbose: return .local
  }
}

func logLevelDto(from level: VILogLevel) -> LogLevelDto {
  switch level {
  case .disabled: return .off
  case .error: return .error
  case .warning: return .warning
  case .info: return .info
  case .debug: return .debug
  case .local: return .verbose
  @unknown default: return .info
  }
}