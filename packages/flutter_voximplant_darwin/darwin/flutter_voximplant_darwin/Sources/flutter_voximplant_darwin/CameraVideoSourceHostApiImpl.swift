import Foundation
#if os(iOS)
  import Flutter
#elseif os(macOS)
  import FlutterMacOS
#else
  #error("Unsupported platform.")
#endif
import VoximplantCalls

final class CameraVideoSourceHostApiImpl: NSObject, CameraVideoSourceHostApi, VICameraVideoSourceDelegate {
  private let flutterApi: CameraVideoSourceFlutterApi
  private var videoSourceState: VideoSourceStateDto = CameraPigeonMapping.idleState()
  private let cameraSource = VICameraVideoSource.shared

  init(binaryMessenger: FlutterBinaryMessenger) {
    flutterApi = CameraVideoSourceFlutterApi(binaryMessenger: binaryMessenger)
    super.init()
    cameraSource.delegate = self
  }

  func dispose() {
    if cameraSource.delegate === self {
      cameraSource.delegate = nil
    }
  }

  func getVideoSourceState() throws -> VideoSourceStateDto {
    videoSourceState
  }

  func getCameraDevices() throws -> [CameraDeviceDto] {
    cameraSource.devices.map(CameraPigeonMapping.cameraDeviceDto)
  }

  func getSelectedCameraDeviceId() throws -> String? {
    cameraSource.currentDevice?.id
  }

  func getPreferredResolution() throws -> CameraResolutionDto {
    CameraPigeonMapping.cameraResolutionDto(size: cameraSource.preferredResolution)
  }

  func selectCameraDevice(deviceId: String) async throws {
    guard let device = cameraSource.devices.first(where: { $0.id == deviceId }) else {
      throw PigeonError(
        code: "cameraNotFound",
        message: "Camera device not found: \(deviceId)",
        details: nil
      )
    }
    try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
      cameraSource.selectCameraDevice(device) { error in
        if let error {
          continuation.resume(throwing: CameraPigeonMapping.pigeonError(for: error))
        } else {
          continuation.resume()
          Self.notifyLocalCameraChanged()
        }
      }
    }
    pushDeviceSnapshots()
  }

  func setPreferredResolution(resolution: CameraResolutionDto) throws {
    let size = CGSize(width: Int(resolution.width), height: Int(resolution.height))
    cameraSource.changePreferredResolution(to: size)
    pushDeviceSnapshots()
  }

  func cameraVideoSourceDidStart(_ source: VICameraVideoSource) {
    updateState(CameraPigeonMapping.startedState())
    Self.notifyLocalCameraChanged()
  }

  static func notifyLocalCameraChanged() {
    DispatchQueue.main.async {
      NotificationCenter.default.post(name: .voximplantLocalCameraChanged, object: nil)
    }
  }

  func cameraVideoSource(_ source: VICameraVideoSource, didStop reason: VILocalVideoSourceStopReason) {
    updateState(CameraPigeonMapping.stoppedState(reason: reason))
    pushDeviceSnapshots()
  }

  func cameraVideoSource(_ source: VICameraVideoSource, didFailWith error: VIVideoSourceError) {
    updateState(CameraPigeonMapping.failedState(error: error))
  }

  private func updateState(_ state: VideoSourceStateDto) {
    videoSourceState = state
    Task { @MainActor in
      try? await flutterApi.onVideoSourceStateChanged(state: state)
    }
  }

  private func pushDeviceSnapshots() {
    let devices = cameraSource.devices.map(CameraPigeonMapping.cameraDeviceDto)
    let selectedId = cameraSource.currentDevice?.id
    Task { @MainActor in
      try? await flutterApi.onCameraDevicesChanged(devices: devices)
      try? await flutterApi.onSelectedCameraDeviceIdChanged(deviceId: selectedId)
      for device in cameraSource.devices {
        let resolution = CameraPigeonMapping.cameraResolutionDto(size: device.resolution)
        try? await flutterApi.onCameraDeviceResolutionChanged(
          deviceId: device.id,
          resolution: resolution
        )
      }
    }
  }
}
