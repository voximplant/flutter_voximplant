import Foundation
import VoximplantCore

final class CoreHostApiImpl: CoreHostApi {

  func initialize() throws {
    VIClient.versionExtension = "flutter-4.0.0-dev"
  }
}
