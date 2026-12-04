#if os(iOS)
  import Flutter
#elseif os(macOS)
  import FlutterMacOS
#else
  #error("Unsupported platform.")
#endif

public class FlutterVoximplantPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let messenger: FlutterBinaryMessenger
#if os(iOS)
    messenger = registrar.messenger()
#elseif os(macOS)
    messenger = registrar.messenger
#else
    messenger = registrar.messenger()
#endif
    let coreApi = CoreHostApiImpl()
    CoreHostApiSetup.setUp(binaryMessenger: messenger, api: coreApi)
    try? coreApi.initialize()

    let loggingApi = LoggingHostApiImpl(binaryMessenger: messenger)
    LoggingHostApiSetup.setUp(binaryMessenger: messenger, api: loggingApi)
  }
}
