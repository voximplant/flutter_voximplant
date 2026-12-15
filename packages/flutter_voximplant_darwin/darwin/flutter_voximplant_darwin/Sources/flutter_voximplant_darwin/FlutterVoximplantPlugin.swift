#if os(iOS)
  import Flutter
#elseif os(macOS)
  import FlutterMacOS
#else
  #error("Unsupported platform.")
#endif

public class FlutterVoximplantPlugin: NSObject, FlutterPlugin {
  private var audioDevices: AudioDeviceHostApiImpl?

  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = FlutterVoximplantPlugin()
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

    let audioDevices = AudioDeviceHostApiImpl(binaryMessenger: messenger)
    instance.audioDevices = audioDevices
    AudioDeviceHostApiSetup.setUp(binaryMessenger: messenger, api: audioDevices)
    registrar.publish(instance)
  }

  public func detachFromEngine(for registrar: FlutterPluginRegistrar) {
    audioDevices?.dispose()
    audioDevices = nil
  }
}
