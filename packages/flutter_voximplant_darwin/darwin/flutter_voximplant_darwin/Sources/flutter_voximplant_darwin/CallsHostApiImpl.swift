import Foundation
import VoximplantCalls

final class CallsHostApiImpl: CallsHostApi {
  func initialize() throws {
    _ = VICallManager.shared
  }
}
