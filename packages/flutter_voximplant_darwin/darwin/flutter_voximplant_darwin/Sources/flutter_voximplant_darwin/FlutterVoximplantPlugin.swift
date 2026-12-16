#if os(iOS)
  import Flutter
#elseif os(macOS)
  import FlutterMacOS
#else
  #error("Unsupported platform.")
#endif

public class FlutterVoximplantPlugin: NSObject, FlutterPlugin {
  private static var clientApi: ClientHostApiImpl?
  private static var callsApi: CallsHostApiImpl?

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

    let callsApi = CallsHostApiImpl(binaryMessenger: messenger)
    FlutterVoximplantPlugin.callsApi = callsApi
    CallsHostApiSetup.setUp(binaryMessenger: messenger, api: callsApi)
    try? callsApi.initialize()
  }

  public func detachFromEngine(for registrar: FlutterPluginRegistrar) {
    FlutterVoximplantPlugin.callsApi?.dispose()
    FlutterVoximplantPlugin.callsApi = nil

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
    CallsHostApiSetup.setUp(binaryMessenger: messenger, api: nil)
    ClientHostApiSetup.setUp(binaryMessenger: messenger, api: nil)
    CoreHostApiSetup.setUp(binaryMessenger: messenger, api: nil)
  }
}
