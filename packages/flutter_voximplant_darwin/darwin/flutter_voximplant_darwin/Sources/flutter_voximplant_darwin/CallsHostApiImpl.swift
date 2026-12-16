#if os(iOS)
  import Flutter
#elseif os(macOS)
  import FlutterMacOS
#else
  #error("Unsupported platform.")
#endif
import Foundation
import VoximplantCalls

final class CallsHostApiImpl: CallsHostApi {
  private let flutterApi: CallsFlutterApi
  private var delegates = [String: CallStateDelegate]()

  init(binaryMessenger: FlutterBinaryMessenger) {
    flutterApi = CallsFlutterApi(binaryMessenger: binaryMessenger)
  }

  func initialize() throws {
    _ = VICallManager.shared
  }

  func create(destination: String, settings: CallSettingsDto) throws -> CallDto {
    let trimmedDestination = destination.trimmingCharacters(in: .whitespacesAndNewlines)
    let nativeSettings = VICallSettings()
    nativeSettings.customData = settings.customData
    nativeSettings.extraHeaders = settings.extraHeaders
    nativeSettings.callKitSupport = settings.callKitSupport
    do {
      let call = try VICallManager.shared.tryCreateCall(
        destination: trimmedDestination,
        settings: nativeSettings
      )
      attachCall(call)
      return CallDto(
        id: call.id,
        direction: try callDirectionDto(call.direction),
        destination: trimmedDestination
      )
    } catch let error as VICreateCallError {
      throw createCallPigeonError(error)
    } catch {
      throw PigeonError(
        code: CallErrorCode.internalError.rawValue,
        message: "Internal error occurred during a call creation.",
        details: nil
      )
    }
  }

  func start(callId: String) throws {
    guard let call = VICallManager.shared.calls[callId] else {
      throw PigeonError(
        code: CallErrorCode.callNotFound.rawValue,
        message: "Call not found.",
        details: nil
      )
    }
    attachCall(call)
    call.start()
    emitConnecting(call: call)
  }

  func hangup(callId: String, headers: [String: String]?) throws {
    guard let call = VICallManager.shared.calls[callId] else {
      throw PigeonError(
        code: CallErrorCode.callNotFound.rawValue,
        message: "Call not found.",
        details: nil
      )
    }
    call.hangup(withHeaders: headers)
  }

  private func attachCall(_ call: VICall) {
    let callId = call.id
    if delegates[callId] == nil {
      let delegate = CallStateDelegate(host: self)
      delegates[callId] = delegate
      call.delegate = delegate
    }
  }

  fileprivate func emitConnecting(call: VICall) {
    Task { @MainActor in
      try? await flutterApi.onCallConnecting(callId: call.id)
    }
  }

  fileprivate func emitRinging(call: VICall, headers: [String: String]?) {
    Task { @MainActor in
      try? await flutterApi.onCallRinging(callId: call.id, headers: headers)
    }
  }

  fileprivate func emitRingingEnded(call: VICall) {
    Task { @MainActor in
      try? await flutterApi.onCallRingingEnded(callId: call.id)
    }
  }

  fileprivate func emitConnected(
    call: VICall,
    withVideo: Bool,
    headers: [String: String]?,
  ) {
    Task { @MainActor in
      try? await flutterApi.onCallConnected(
        callId: call.id,
        withVideo: withVideo,
        headers: headers
      )
    }
  }

  fileprivate func emitReconnecting(call: VICall) {
    Task { @MainActor in
      try? await flutterApi.onCallReconnecting(callId: call.id)
    }
  }

  fileprivate func emitReconnected(call: VICall, withVideo: Bool) {
    Task { @MainActor in
      try? await flutterApi.onCallReconnected(callId: call.id, withVideo: withVideo)
    }
  }

  fileprivate func emitDisconnected(
    call: VICall,
    reason: VICallDisconnectReason,
    headers: [String: String]?,
  ) {
    Task { @MainActor in
      try? await flutterApi.onCallDisconnecting(callId: call.id)
      try? await flutterApi.onCallDisconnected(
        callId: call.id,
        reason: mapDisconnectReason(reason),
        headers: headers
      )
    }
  }

  fileprivate func emitFailed(
    call: VICall,
    error: VICallConnectionError,
    headers: [String: String]?,
  ) {
    Task { @MainActor in
      try? await flutterApi.onCallFailed(
        callId: call.id,
        code: Int64(error.code),
        message: error.description,
        headers: headers
      )
    }
  }

  private func mapDisconnectReason(
    _ reason: VICallDisconnectReason,
  ) -> CallDisconnectReasonDto {
    switch reason {
    case .answeredElsewhere:
      return .answeredElsewhere
    case .localEnded:
      return .localEnded
    case .remoteEnded:
      return .remoteEnded
    case .connectionLost:
      return .connectionLost
    @unknown default:
      return .remoteEnded
    }
  }

  private func callDirectionDto(_ direction: VICallDirection) throws -> CallDirectionDto {
    switch direction {
    case .incoming:
      return .incoming
    case .outgoing:
      return .outgoing
    @unknown default:
      throw PigeonError(
        code: CallErrorCode.internalError.rawValue,
        message: "Unknown call direction.",
        details: nil
      )
    }
  }

  private func createCallPigeonError(_ error: VICreateCallError) -> PigeonError {
    PigeonError(
      code: CallErrorCode(error).rawValue,
      message: error.description,
      details: nil
    )
  }
}

private final class CallStateDelegate: NSObject, VICallDelegate {
  private weak var host: CallsHostApiImpl?

  init(host: CallsHostApiImpl) {
    self.host = host
  }

  func call(
    _ call: VICall,
    didStartRingingWithHeaders headers: [String: String]?,
  ) {
    host?.emitRinging(call: call, headers: headers)
  }

  func callDidStopRinging(_ call: VICall) {
    host?.emitRingingEnded(call: call)
  }

  func call(
    _ call: VICall,
    didConnectWithVideo video: Bool,
    headers: [String: String]?,
  ) {
    host?.emitConnected(call: call, withVideo: video, headers: headers)
  }

  func callDidStartReconnecting(_ call: VICall) {
    host?.emitReconnecting(call: call)
  }

  func callDidReconnect(_ call: VICall) {
    host?.emitReconnected(call: call, withVideo: false)
  }

  func call(
    _ call: VICall,
    didDisconnectWithReason reason: VICallDisconnectReason,
    headers: [String: String]?,
  ) {
    host?.emitDisconnected(call: call, reason: reason, headers: headers)
  }

  func call(
    _ call: VICall,
    didFailWithError error: VICallConnectionError,
    headers: [String: String]?,
  ) {
    host?.emitFailed(call: call, error: error, headers: headers)
  }
}

/// Platform codes for [VICreateCallError] passed to Dart [CallError].
private enum CallErrorCode: String {
  case callNotFound
  case clientNotLoggedIn
  case invalidArgument
  case operationIsNotSupported
  case internalError

  init(_ error: VICreateCallError) {
    switch error {
    case .notLoggedIn:
      self = .clientNotLoggedIn
    case .emptyDestination:
      self = .invalidArgument
    case .unsupportedForExtension:
      self = .operationIsNotSupported
    case .internalError:
      self = .internalError
    }
  }
}
