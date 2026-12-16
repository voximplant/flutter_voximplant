#if os(iOS)
  import Flutter
#elseif os(macOS)
  import FlutterMacOS
#else
  #error("Unsupported platform.")
#endif

public class FlutterVoximplantPlugin: NSObject, FlutterPlugin {
  private static var clientApi: ClientHostApiImpl?

  public static func register(with registrar: FlutterPluginRegistrar) {
    let messenger: FlutterBinaryMessenger
#if os(iOS)
    messenger = registrar.messenger()
#elseif os(macOS)
    messenger = registrar.messenger
#else
    messenger = registrar.messenger()
#endif
    let api = CoreHostApiImpl()
    CoreHostApiSetup.setUp(binaryMessenger: messenger, api: api)
    try? api.initialize()

    let clientApi = ClientHostApiImpl(binaryMessenger: messenger)
    FlutterVoximplantPlugin.clientApi = clientApi
    ClientHostApiSetup.setUp(binaryMessenger: messenger, api: clientApi)

    let calls = CallsHostApiImpl(binaryMessenger: messenger)
    CallsHostApiSetup.setUp(binaryMessenger: messenger, api: calls)
    try? calls.initialize()
  }

  public func detachFromEngine(for registrar: FlutterPluginRegistrar) {
    FlutterVoximplantPlugin.clientApi?.dispose()
    FlutterVoximplantPlugin.clientApi = nil
    let messenger: FlutterBinaryMessenger
#if os(iOS)
    messenger = registrar.messenger()
#elseif os(macOS)
    messenger = registrar.messenger
#else
    messenger = registrar.messenger()
#endif
    ClientHostApiSetup.setUp(binaryMessenger: messenger, api: nil)
    CallsHostApiSetup.setUp(binaryMessenger: messenger, api: nil)
    CoreHostApiSetup.setUp(binaryMessenger: messenger, api: nil)
  }
}
