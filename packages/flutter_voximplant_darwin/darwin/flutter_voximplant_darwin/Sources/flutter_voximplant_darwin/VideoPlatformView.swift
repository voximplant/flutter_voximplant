import Foundation
#if os(iOS)
  import Flutter
  import UIKit
#elseif os(macOS)
  import AVFoundation
  import FlutterMacOS
  import AppKit
#else
  #error("Unsupported platform.")
#endif
import VoximplantCalls

extension Notification.Name {
  static let voximplantLocalCameraChanged = Notification.Name(
    "flutter_voximplant.localCameraChanged"
  )
}

#if os(iOS)
final class VideoViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    VoximplantVideoPlatformView(frame: frame, viewId: viewId, messenger: messenger)
  }
}

final class VoximplantVideoPlatformView: NSObject, FlutterPlatformView {
  private let renderer: VIVideoRendererUIView
  private let messenger: FlutterBinaryMessenger
  private let channelSuffix: String
  private var streamId = ""
  private var scaleName = "fit"

  init(frame: CGRect, viewId: Int64, messenger: FlutterBinaryMessenger) {
    let renderer = VIVideoRendererUIView(resizeMode: Self.resizeMode("fit"))
    renderer.frame = frame
    renderer.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    self.renderer = renderer
    self.messenger = messenger
    channelSuffix = "\(viewId)"
    super.init()
    VideoViewHostApiSetup.setUp(binaryMessenger: messenger, api: self, messageChannelSuffix: channelSuffix)
  }

  fileprivate func applyScale() {
    renderer.resizeMode = Self.resizeMode(scaleName)
  }

  func view() -> UIView {
    renderer
  }

  deinit {
    detach()
    VideoViewHostApiSetup.setUp(binaryMessenger: messenger, api: nil, messageChannelSuffix: channelSuffix)
  }
}
#elseif os(macOS)
final class VideoViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(withViewIdentifier viewId: Int64, arguments args: Any?) -> NSView {
    VoximplantVideoPlatformView(viewId: viewId, messenger: messenger)
  }
}

final class VoximplantVideoPlatformView: NSView, VIVideoRendererNSViewDelegate {
  private let host = NSView()
  private let renderer: VIVideoRendererNSView
  private let messenger: FlutterBinaryMessenger
  private let channelSuffix: String
  private var streamId = ""
  private var scaleName = "fit"
  private var videoSize = CGSize.zero
  private var placing = false

  init(viewId: Int64, messenger: FlutterBinaryMessenger) {
    renderer = VIVideoRendererNSView(resizeMode: .fit)
    self.messenger = messenger
    channelSuffix = "\(viewId)"
    super.init(frame: .zero)
    wantsLayer = true
    layer?.backgroundColor = NSColor.black.cgColor
    layer?.masksToBounds = true
    addSubview(host)
    host.addSubview(renderer)
    renderer.delegate = self
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(localCameraChanged),
      name: .voximplantLocalCameraChanged,
      object: nil
    )
    VideoViewHostApiSetup.setUp(binaryMessenger: messenger, api: self, messageChannelSuffix: channelSuffix)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) is not used")
  }

  override var isFlipped: Bool {
    true
  }

  override func layout() {
    super.layout()
    placeVideo()
  }

  override func setFrameSize(_ newSize: NSSize) {
    super.setFrameSize(newSize)
    placeVideo()
  }

  fileprivate func applyScale() {
    placeVideo()
  }

  private func placeVideo() {
    guard !placing else {
      return
    }
    placing = true
    defer { placing = false }

    let fitted = fittedMetalFrame(in: bounds)
    host.frame = fitted
    renderer.frame = NSRect(origin: .zero, size: fitted.size)
    updateMirror()
  }

  private func updateMirror() {
    host.wantsLayer = true
    guard let layer = host.layer else {
      return
    }
    let mirror = VICameraVideoSource.shared.currentDevice?.type == .frontCamera
    guard mirror, host.bounds.width > 0 else {
      layer.sublayerTransform = CATransform3DIdentity
      return
    }
    var transform = CATransform3DIdentity
    transform = CATransform3DTranslate(transform, host.bounds.width, 0, 0)
    transform = CATransform3DScale(transform, -1, 1, 1)
    layer.sublayerTransform = transform
  }

  @objc private func localCameraChanged() {
    placeVideo()
  }

  private func fittedMetalFrame(in parent: NSRect) -> NSRect {
    guard videoSize.width > 0, videoSize.height > 0, parent.width > 0, parent.height > 0 else {
      return NSRect(origin: .zero, size: parent.size)
    }
    var videoFrame = AVMakeRect(
      aspectRatio: videoSize,
      insideRect: CGRect(origin: .zero, size: parent.size)
    )
    if scaleName == "fill" {
      let scale = max(parent.width / videoFrame.width, parent.height / videoFrame.height)
      videoFrame.size.width *= scale
      videoFrame.size.height *= scale
    }
    return NSRect(
      x: parent.midX - videoFrame.width / 2,
      y: parent.midY - videoFrame.height / 2,
      width: videoFrame.width,
      height: videoFrame.height
    )
  }

  func videoView(_ videoView: VIVideoRendererNSView, didChangeVideoSize size: CGSize) {
    videoSize = size
    placeVideo()
  }

  deinit {
    NotificationCenter.default.removeObserver(self)
    detach()
    VideoViewHostApiSetup.setUp(binaryMessenger: messenger, api: nil, messageChannelSuffix: channelSuffix)
  }
}
#endif

extension VoximplantVideoPlatformView: VideoViewHostApi {
  fileprivate static func resizeMode(_ scaleName: String) -> VIVideoResizeMode {
    scaleName == "fill" ? .fill : .fit
  }

  func setStream(streamId: String) throws {
    rebind(streamId)
  }

  func setScaleType(scale: VideoScaleTypeDto) throws {
    scaleName = scale == .fill ? "fill" : "fit"
    applyScale()
  }

  fileprivate func bind(_ id: String) {
    streamId = id
    guard !id.isEmpty else {
      return
    }
    guard let stream = LocalVideoStreamStore.shared.stream(id: id) else {
      NSLog("flutter_voximplant: video stream not found: \(id)")
      return
    }
    stream.addRenderer(renderer) { [weak self] error in
      guard let self, self.streamId == id else {
        return
      }
      if let error {
        NSLog(
          "flutter_voximplant: video renderer error: %@",
          error.localizedDescription
        )
      }
    }
  }

  fileprivate func rebind(_ id: String) {
    detach()
    bind(id)
  }

  fileprivate func detach() {
    LocalVideoStreamStore.shared.stream(id: streamId)?.removeRenderer(renderer)
  }
}