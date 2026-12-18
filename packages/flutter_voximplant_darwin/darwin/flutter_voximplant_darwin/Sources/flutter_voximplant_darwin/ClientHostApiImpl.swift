#if os(iOS)
  import Flutter
#elseif os(macOS)
  import FlutterMacOS
#else
  #error("Unsupported platform.")
#endif
import Foundation
import VoximplantCore

final class ClientHostApiImpl: NSObject, ClientHostApi, VIClientSessionDelegate {
  private let flutterApi: ClientFlutterApi
  private var lastDisconnectReason: DisconnectReasonDto = .alreadyDisconnected

  init(binaryMessenger: FlutterBinaryMessenger) {
    flutterApi = ClientFlutterApi(binaryMessenger: binaryMessenger)
    super.init()
    VIClient.shared.delegate = self
    emitCurrentState()
  }

  func dispose() {
    if VIClient.shared.delegate === self {
      VIClient.shared.delegate = nil
    }
  }

  func readClientState() throws -> ClientStateDto {
    mapClientState(VIClient.shared.state, lastDisconnectReason: lastDisconnectReason)
  }

  func connect(options: ConnectOptionsDto) async throws {
    let node = mapNode(options.node)
    emitCurrentState()
    try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
      VIClient.shared.connect(to: node, gateways: options.gateways) { error in
        if let error {
          continuation.resume(
            throwing: PigeonError(
              code: Self.mapConnectionErrorCode(error.type),
              message: error.localizedDescription,
              details: nil
            )
          )
        } else {
          continuation.resume()
        }
        self.emitCurrentState()
      }
    }
  }

  func disconnect() throws {
    VIClient.shared.disconnect()
    emitCurrentState()
  }

  func loginWithPassword(username: String, password: String) async throws -> LoginDataDto {
    try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<LoginDataDto, Error>) in
      VIClient.shared.login(withPassword: password, user: username) { result, error in
        self.completeLogin(result: result, error: error, continuation: continuation)
      }
    }
  }

  func loginWithAccessToken(username: String, accessToken: String) async throws -> LoginDataDto {
    try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<LoginDataDto, Error>) in
      VIClient.shared.login(withToken: accessToken, user: username) { result, error in
        self.completeLogin(result: result, error: error, continuation: continuation)
      }
    }
  }

  func requestOneTimeKey(username: String) async throws -> String {
    try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<String, Error>) in
      VIClient.shared.requestOneTimeKey(forUser: username) { key, error in
        if let error {
          continuation.resume(
            throwing: PigeonError(
              code: Self.mapLoginErrorCode(error.type),
              message: error.localizedDescription,
              details: nil
            )
          )
        } else if let key {
          continuation.resume(returning: key)
        } else {
          continuation.resume(
            throwing: PigeonError(
              code: "internalError",
              message: "One-time key is missing",
              details: nil
            )
          )
        }
      }
    }
  }

  func loginWithOneTimeKey(username: String, hash: String) async throws -> LoginDataDto {
    try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<LoginDataDto, Error>) in
      VIClient.shared.login(withOneTimeKey: hash, user: username) { result, error in
        self.completeLogin(result: result, error: error, continuation: continuation)
      }
    }
  }

  func registerPushToken(pushToken: String, bundleId: String?) async throws {
#if os(iOS)
    let token = try Self.voipToken(from: pushToken)
    try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
      VIClient.shared.registerVoIPPushNotificationsToken(token, bundleId: bundleId) { error in
        if let error {
          continuation.resume(throwing: Self.pushTokenFailure(error))
        } else {
          continuation.resume()
        }
      }
    }
#else
    throw Self.pushUnavailable()
#endif
  }

  func unregisterPushToken(pushToken: String, bundleId: String?) async throws {
#if os(iOS)
    let token = try Self.voipToken(from: pushToken)
    try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
      VIClient.shared.unregisterVoIPPushNotificationsToken(token, bundleId: bundleId) { error in
        if let error {
          continuation.resume(throwing: Self.pushTokenFailure(error))
        } else {
          continuation.resume()
        }
      }
    }
#else
    throw Self.pushUnavailable()
#endif
  }

  func handlePushNotification(payloadJson: String) async throws -> String? {
#if os(iOS)
    let payload = try Self.pushPayload(from: payloadJson)
    return VIClient.shared.handlePushNotification(pushPayload: payload)?.uuidString
#else
    throw Self.pushUnavailable()
#endif
  }

  func refreshTokens(username: String, refreshToken: String) async throws -> LoginDataDto {
    try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<LoginDataDto, Error>) in
      VIClient.shared.refreshTokens(forUser: username, refreshToken: refreshToken) { auth, error in
        if let error {
          continuation.resume(
            throwing: PigeonError(
              code: Self.mapLoginErrorCode(error.type),
              message: String(describing: error.type),
              details: nil
            )
          )
        } else if let auth {
          continuation.resume(
            returning: LoginDataDto(
              displayName: nil,
              accessToken: auth.accessToken,
              refreshToken: auth.refreshToken,
              accessTokenLifetimeSeconds: Int64(auth.accessExpire),
              refreshTokenLifetimeSeconds: Int64(auth.refreshExpire)
            )
          )
        } else {
          continuation.resume(
            throwing: PigeonError(
              code: "internalError",
              message: "Refresh completed without auth tokens",
              details: nil
            )
          )
        }
      }
    }
  }

  private func completeLogin(
    result: VILoginResult?,
    error: VILoginError?,
    continuation: CheckedContinuation<LoginDataDto, Error>
  ) {
    if let error {
      continuation.resume(
        throwing: PigeonError(
          code: Self.mapLoginErrorCode(error.type),
          message: String(describing: error.type),
          details: nil
        )
      )
    } else if let auth = result?.auth {
      let displayName = result?.displayName
      continuation.resume(
        returning: LoginDataDto(
          displayName: displayName?.isEmpty == true ? nil : displayName,
          accessToken: auth.accessToken,
          refreshToken: auth.refreshToken,
          accessTokenLifetimeSeconds: Int64(auth.accessExpire),
          refreshTokenLifetimeSeconds: Int64(auth.refreshExpire)
        )
      )
    } else {
      continuation.resume(
        throwing: PigeonError(
          code: "internalError",
          message: "Login completed without auth tokens",
          details: nil
        )
      )
    }
    emitCurrentState()
  }

  func client(_ client: VIClient, didDisconnectWithReason reason: VIDisconnectReason) {
    lastDisconnectReason = mapDisconnectReason(reason)
    emitCurrentState()
  }

  func clientDidStartReconnecting(_ client: VIClient) {
    emitCurrentState()
  }

  func clientDidReconnect(_ client: VIClient) {
    emitCurrentState()
  }

  private func emitCurrentState() {
    Task { @MainActor in
      try? await flutterApi.onClientStateChanged(
        state: mapClientState(VIClient.shared.state, lastDisconnectReason: lastDisconnectReason)
      )
    }
  }

  private func mapClientState(
    _ state: VIClientState,
    lastDisconnectReason: DisconnectReasonDto
  ) -> ClientStateDto {
    switch state {
    case .disconnected:
      return ClientStateDto(kind: .disconnected, disconnectReason: lastDisconnectReason)
    case .disconnecting:
      return ClientStateDto(kind: .disconnecting, disconnectReason: nil)
    case .connecting:
      return ClientStateDto(kind: .connecting, disconnectReason: nil)
    case .reconnecting:
      return ClientStateDto(kind: .reconnecting, disconnectReason: nil)
    case .connected:
      return ClientStateDto(kind: .connected, disconnectReason: nil)
    case .loggingIn:
      return ClientStateDto(kind: .loggingIn, disconnectReason: nil)
    case .loggedIn:
      return ClientStateDto(kind: .loggedIn, disconnectReason: nil)
    @unknown default:
      return ClientStateDto(kind: .disconnected, disconnectReason: lastDisconnectReason)
    }
  }

  private func mapNode(_ node: NodeDto) -> VINode {
    switch node {
    case .node1: return .node1
    case .node2: return .node2
    case .node3: return .node3
    case .node4: return .node4
    case .node5: return .node5
    case .node6: return .node6
    case .node7: return .node7
    case .node8: return .node8
    case .node9: return .node9
    case .node10: return .node10
    case .node11: return .node11
    case .node12: return .node12
    case .node13: return .node13
    }
  }

  private func mapDisconnectReason(_ reason: VIDisconnectReason) -> DisconnectReasonDto {
    switch reason {
    case .alreadyDisconnected: return .alreadyDisconnected
    case .userInitiated: return .userInitiated
    case .connectionLost: return .connectionLost
    case .appMovedToBackground: return .appMovedToBackground
    @unknown default: return .alreadyDisconnected
    }
  }

  private static func mapLoginErrorCode(_ type: VILoginErrorType) -> String {
    switch type {
    case .accountFrozen: return "accountFrozen"
    case .internalError: return "internalError"
    case .interrupted: return "interrupted"
    case .invalidPassword: return "invalidPassword"
    case .invalidState: return "invalidState"
    case .invalidUser: return "invalidUsername"
    case .mauAccessDenied: return "mauAccessDenied"
    case .networkIssues: return "networkIssues"
    case .timeout: return "timeout"
    case .tokenExpired: return "tokenExpired"
    @unknown default: return "internalError"
    }
  }

#if os(iOS)
  private static func voipToken(from token: String) throws -> Data {
    let cleaned = token.filter { !$0.isWhitespace }
    guard !cleaned.isEmpty, cleaned.count.isMultiple(of: 2) else {
      throw PigeonError(
        code: "invalidToken",
        message: "Push token is not a hexadecimal string",
        details: nil
      )
    }
    var data = Data(capacity: cleaned.count / 2)
    var index = cleaned.startIndex
    while index < cleaned.endIndex {
      let next = cleaned.index(index, offsetBy: 2)
      guard let byte = UInt8(cleaned[index..<next], radix: 16) else {
        throw PigeonError(
          code: "invalidToken",
          message: "Push token is not a hexadecimal string",
          details: nil
        )
      }
      data.append(byte)
      index = next
    }
    return data
  }

  private static func pushPayload(from payloadJson: String) throws -> [AnyHashable: Any] {
    guard let data = payloadJson.data(using: .utf8),
          let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
      throw PigeonError(
        code: "internalError",
        message: "Push payload is not a JSON object",
        details: nil
      )
    }
    var payload: [AnyHashable: Any] = [:]
    for (key, value) in object {
      payload[AnyHashable(key)] = value
    }
    return payload
  }

  private static func pushTokenFailure(_ error: VIPushTokenError) -> PigeonError {
    PigeonError(
      code: mapPushTokenErrorCode(error.type),
      message: String(describing: error.type),
      details: nil
    )
  }

  private static func mapPushTokenErrorCode(_ type: VIPushTokenErrorType) -> String {
    switch type {
    case .timeout: return "timeout"
    case .invalidToken: return "invalidToken"
    case .canceled: return "cancelled"
    case .connectionClosed: return "connectionClosed"
    case .internalError: return "internalError"
    @unknown default: return "internalError"
    }
  }
#endif

#if os(macOS)
  private static func pushUnavailable() -> PigeonError {
    PigeonError(
      code: "internalError",
      message: "Push notifications are unavailable on macOS",
      details: nil
    )
  }
#endif

  private static func mapConnectionErrorCode(_ type: VIConnectionErrorType) -> String {
    switch type {
    case .internalError: return "internalError"
    case .interrupted: return "interrupted"
    case .invalidState: return "invalidState"
    case .networkIssues: return "networkIssues"
    case .timeout: return "timeout"
    @unknown default: return "internalError"
    }
  }
}