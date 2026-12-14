import CoreGraphics
import Foundation
import VoximplantCalls

enum CameraPigeonMapping {
  static func idleState() -> VideoSourceStateDto {
    VideoSourceStateDto(kind: .idle)
  }

  static func startedState() -> VideoSourceStateDto {
    VideoSourceStateDto(kind: .started)
  }

  static func stoppedState(reason: VILocalVideoSourceStopReason) -> VideoSourceStateDto {
    VideoSourceStateDto(kind: .stopped, stopReason: stopReasonDto(reason))
  }

  static func failedState(error: VIVideoSourceError) -> VideoSourceStateDto {
    VideoSourceStateDto(
      kind: .failed,
      errorCode: errorCodeDto(error.type),
      message: error.localizedDescription
    )
  }

  static func cameraDeviceDto(device: VICameraDevice) -> CameraDeviceDto {
    let resolution = device.resolution
    return CameraDeviceDto(
      id: device.id,
      type: cameraDeviceTypeDto(device.type),
      resolution: CameraResolutionDto(
        width: Int64(resolution.width),
        height: Int64(resolution.height)
      )
    )
  }

  static func cameraResolutionDto(size: CGSize) -> CameraResolutionDto {
    CameraResolutionDto(width: Int64(size.width), height: Int64(size.height))
  }

  static func videoSourceErrorCode(for error: VIVideoSourceError) -> VideoSourceErrorCodeDto {
    errorCodeDto(error.type)
  }

  static func hostCode(for error: VIVideoSourceError) -> String {
    String(describing: errorCodeDto(error.type))
  }

  static func pigeonError(for error: VIVideoSourceError) -> PigeonError {
    PigeonError(
      code: String(describing: errorCodeDto(error.type)),
      message: error.localizedDescription,
      details: nil
    )
  }

  private static func cameraDeviceTypeDto(_ type: VICameraDeviceType) -> CameraDeviceTypeDto {
    switch type {
    case .frontCamera:
      return .front
    case .backCamera:
      return .back
    case .externalCamera:
      return .external
    case .unknown:
      return .unknown
    @unknown default:
      return .unknown
    }
  }

  private static func stopReasonDto(_ reason: VILocalVideoSourceStopReason) -> VideoSourceStopReasonDto {
    switch reason {
    case .normal:
      return .normal
    case .bySystem:
      return .bySystem
    @unknown default:
      return .bySystem
    }
  }

  private static func errorCodeDto(_ type: VIVideoSourceErrorType) -> VideoSourceErrorCodeDto {
    switch type {
    case .cameraNotFound:
      return .cameraNotFound
    case .permissionRequired:
      return .permissionRequired
    case .interrupted:
      return .interrupted
    case .deviceAlreadyUsedByAnotherSession:
      return .deviceAlreadyUsedByAnotherSession
    case .deviceInUseByAnotherApplication:
      return .deviceInUseByAnotherApplication
    case .failedToConfigureInput:
      return .failedToConfigureInput
    case .failedToStart:
      return .failedToStart
    case .internalError:
      return .internalError
    case .mediaServicesFailure:
      return .mediaServicesFailure
    case .mediaServicesWereReset:
      return .mediaServicesWereReset
    case .outOfMemory:
      return .outOfMemory
    @unknown default:
      return .internalError
    }
  }
}
