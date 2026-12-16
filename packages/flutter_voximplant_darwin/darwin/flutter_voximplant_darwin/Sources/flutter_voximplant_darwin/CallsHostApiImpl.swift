#if os(iOS)
  import Flutter
#elseif os(macOS)
  import FlutterMacOS
#else
  #error("Unsupported platform.")
#endif
import Foundation
#if os(iOS)
import VoximplantCalls
import VoximplantCore
#endif

final class CallsHostApiImpl: NSObject, CallsHostApi {
  private let flutterApi: CallsFlutterApi

  init(binaryMessenger: FlutterBinaryMessenger) {
    flutterApi = CallsFlutterApi(binaryMessenger: binaryMessenger)
    super.init()
  }

  func initialize() throws {
#if os(iOS)
    _ = VICallManager.shared
    VICallManager.shared.delegate = self
#endif
  }

  func dispose() {
#if os(iOS)
    if VICallManager.shared.delegate === self {
      VICallManager.shared.delegate = nil
    }
#endif
  }
}

#if os(iOS)
extension CallsHostApiImpl: VICallManagerDelegate {
  func callManager(
    _: VICallManager,
    didReceiveIncomingCall _: VICall,
    withVideo _: Bool,
    headers _: [String: String]?
  ) {
  }

  func callManager(
    _: VICallManager,
    pushDidExpire callKitUUID: UUID,
    reason: VIPushExpireReason
  ) {
    let mapped = Self.mapPushExpiredReason(reason)
    Task { @MainActor in
      try? await flutterApi.onPushExpired(uuid: callKitUUID.uuidString, reason: mapped)
    }
  }

  private static func mapPushExpiredReason(_ reason: VIPushExpireReason) -> PushExpiredReasonDto {
    switch reason {
    case .unknown: return .unknown
    case .sessionTerminated: return .sessionTerminated
    case .callNotFound: return .callNotFound
    case .answeredElsewhere: return .answeredElsewhere
    case .callAlreadyEnded: return .callAlreadyEnded
    case .callNotCreated: return .callNotCreated
    case .feedbackPayloadInvalid: return .feedbackPayloadInvalid
    @unknown default: return .unknown
    }
  }
}
#endif
