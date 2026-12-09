#if os(iOS)
  import Flutter
#elseif os(macOS)
  import FlutterMacOS
#else
  #error("Unsupported platform.")
#endif

public class FlutterVoximplantPlugin: NSObject, FlutterPlugin {
  private var messenger: FlutterBinaryMessenger?
  private var camera: CameraVideoSourceHostApiImpl?

  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = FlutterVoximplantPlugin()
    registrar.publish(instance)
    instance.attach(to: registrar)
  }

  public func detachFromEngine(for registrar: FlutterPluginRegistrar) {
    camera?.dispose()
    camera = nil
    if let messenger {
      CameraVideoSourceHostApiSetup.setUp(binaryMessenger: messenger, api: nil)
      CallsHostApiSetup.setUp(binaryMessenger: messenger, api: nil)
      CoreHostApiSetup.setUp(binaryMessenger: messenger, api: nil)
    }
    messenger = nil
  }

  private func attach(to registrar: FlutterPluginRegistrar) {
    let messenger: FlutterBinaryMessenger
#if os(iOS)
    messenger = registrar.messenger()
#elseif os(macOS)
    messenger = registrar.messenger
#else
    messenger = registrar.messenger()
#endif
    self.messenger = messenger
    let api = CoreHostApiImpl()
    CoreHostApiSetup.setUp(binaryMessenger: messenger, api: api)
    try? api.initialize()
    let calls = CallsHostApiImpl()
    CallsHostApiSetup.setUp(binaryMessenger: messenger, api: calls)
    try? calls.initialize()
    let camera = CameraVideoSourceHostApiImpl(binaryMessenger: messenger)
    self.camera = camera
    CameraVideoSourceHostApiSetup.setUp(binaryMessenger: messenger, api: camera)
  }
}
