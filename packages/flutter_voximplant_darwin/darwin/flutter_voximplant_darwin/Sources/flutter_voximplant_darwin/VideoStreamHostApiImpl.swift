import Foundation
#if os(iOS)
  import Flutter
#elseif os(macOS)
  import FlutterMacOS
#else
  #error("Unsupported platform.")
#endif
import VoximplantCalls

let videoViewType = "com.voximplant.flutter_voximplant/video_view"

final class LocalVideoStreamStore {
  static let shared = LocalVideoStreamStore()

  private var streams: [String: VILocalVideoStream] = [:]

  func create() -> String {
    guard let stream = VILocalVideoStream(videoSource: VICameraVideoSource.shared) else {
      NSLog("flutter_voximplant: VILocalVideoStream(videoSource:) returned nil")
      return ""
    }
    streams[stream.id] = stream
    return stream.id
  }

  func stream(id: String) -> VILocalVideoStream? {
    streams[id]
  }

  func releaseAll() {
    for id in Array(streams.keys) {
      release(id: id)
    }
  }

  func release(id: String) {
    streams.removeValue(forKey: id)?.removeAllRenderers()
  }
}

final class VideoStreamHostApiImpl: NSObject, VideoStreamHostApi {
  func createLocalVideoStream() throws -> String {
    LocalVideoStreamStore.shared.create()
  }

  func releaseLocalVideoStream(id: String) throws {
    LocalVideoStreamStore.shared.release(id: id)
  }
}
