import Foundation
import os
#if os(iOS)
  import Flutter
  import VoximplantCore
#elseif os(macOS)
  import FlutterMacOS
#else
  #error("Unsupported platform.")
#endif

final class AudioDeviceHostApiImpl: AudioDeviceHostApi {
  private let flutterApi: AudioDeviceFlutterApi
  private var observing = false

  init(binaryMessenger: FlutterBinaryMessenger) {
    flutterApi = AudioDeviceFlutterApi(binaryMessenger: binaryMessenger)
  }

  func dispose() {
    #if os(iOS)
      if VIAudioManager.shared.delegate === self {
        VIAudioManager.shared.delegate = nil
      }
    #endif
    observing = false
  }

  func startObserving() throws {
    if observing {
      return
    }
    observing = true
    #if os(iOS)
      // VIAudioManager has a single delegate. Observing replaces any previous one.
      VIAudioManager.shared.delegate = self
      emitState()
    #else
      emitOutputDevices([])
      emitSelectedOutputDevice(nil)
    #endif
  }

  func selectOutputDevice(id: String) async throws {
    #if os(iOS)
      guard let device = VIAudioManager.shared.deviceList.first(where: { $0.id == id }) else {
        throw Self.pigeonError(
          .noSuchDeviceInList,
          "Requested audio device does not exist in the current audio device list."
        )
      }
      try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
        VIAudioManager.shared.setActiveDevice(device) { error in
          if let error {
            continuation.resume(throwing: Self.pigeonError(from: error))
          } else {
            continuation.resume()
          }
        }
      }
      emitSelectedOutputDevice(Self.outputDevice(device))
    #else
      throw Self.pigeonError(
        .unsupportedDevice,
        "Selecting an audio device is unavailable on macOS."
      )
    #endif
  }

  #if os(iOS)
    private static func outputDevices() -> [OutputAudioDevicePigeon] {
      VIAudioManager.shared.deviceList.compactMap(Self.outputDevice)
    }

    private static func outputDevice(_ device: VIAudioDevice) -> OutputAudioDevicePigeon? {
      let type: AudioDeviceTypePigeon
      switch device.type {
      case .bluetooth:
        type = .bluetooth
      case .receiver:
        type = .earpiece
      case .speaker:
        type = .speaker
      case .wired:
        type = .wiredHeadset
      case .unsupported:
        return nil
      @unknown default:
        return nil
      }
      return OutputAudioDevicePigeon(id: device.id, name: device.name, type: type)
    }

    private static func selectedOutputDevice() -> OutputAudioDevicePigeon? {
      guard let device = VIAudioManager.shared.currentDevice else {
        return nil
      }
      return outputDevice(device)
    }

    private static func pigeonError(from error: VIAudioDeviceError) -> PigeonError {
      let code: AudioDeviceErrorCode
      switch error.type {
      case .noSuchDeviceInDeviceList:
        code = .noSuchDeviceInList
      case .deviceAlreadyActive:
        code = .deviceAlreadyActive
      case .unsupportedDevice:
        code = .unsupportedDevice
      case .internalError:
        code = .internalError
      @unknown default:
        code = .internalError
      }
      return pigeonError(code, error.description)
    }

    private func emitState() {
      emitOutputDevices(Self.outputDevices())
      emitSelectedOutputDevice(Self.selectedOutputDevice())
    }
  #endif

  private func emitOutputDevices(_ devices: [OutputAudioDevicePigeon]) {
    Task { @MainActor in
      do {
        try await flutterApi.onOutputDevicesChanged(devices: devices)
      } catch {
        Self.log.error("Failed to send the audio device list: \(error, privacy: .public)")
      }
    }
  }

  private func emitSelectedOutputDevice(_ device: OutputAudioDevicePigeon?) {
    Task { @MainActor in
      do {
        try await flutterApi.onSelectedOutputDeviceChanged(device: device)
      } catch {
        Self.log.error("Failed to send the selected audio device: \(error, privacy: .public)")
      }
    }
  }

  private static let log = Logger(
    subsystem: "com.voximplant.flutter_voximplant_darwin",
    category: "AudioDevice"
  )

  private static func pigeonError(_ code: AudioDeviceErrorCode, _ message: String) -> PigeonError {
    PigeonError(code: code.rawValue, message: message, details: nil)
  }
}

private enum AudioDeviceErrorCode: String {
  case noSuchDeviceInList
  case deviceAlreadyActive
  case unsupportedDevice
  case internalError
}

#if os(iOS)
  extension AudioDeviceHostApiImpl: VIAudioManagerDelegate {
    func audioManager(_ audioManager: VIAudioManager, didAddDevice device: VIAudioDevice) {
      emitState()
    }

    func audioManager(_ audioManager: VIAudioManager, didRemoveDevice device: VIAudioDevice) {
      emitState()
    }

    func audioManager(_ audioManager: VIAudioManager, didReceiveError error: VIAudioDeviceError) {
      emitState()
    }
  }
#endif
