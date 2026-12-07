import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'audio/audio_device.dart';

abstract class FlutterVoximplantCorePlatform extends PlatformInterface {
  FlutterVoximplantCorePlatform() : super(token: _token);

  static final Object _token = Object();

  static FlutterVoximplantCorePlatform _instance =
      _PlaceholderFlutterVoximplantCorePlatform();

  static FlutterVoximplantCorePlatform get instance => _instance;

  static set instance(FlutterVoximplantCorePlatform implementation) {
    PlatformInterface.verifyToken(implementation, _token);
    _instance = implementation;
  }

  bool get isBuiltInPlaceholder => false;

  /// Available audio output devices.
  Stream<List<OutputAudioDevice>> get outputDevices =>
      throw UnimplementedError('outputDevices');

  /// Currently selected output device.
  Stream<OutputAudioDevice?> get selectedOutputDevice =>
      throw UnimplementedError('selectedOutputDevice');

  /// Selects [device].
  ///
  /// Throws [AudioDeviceException] when [device] is missing from the current
  /// list, is already selected, or the platform rejects it.
  Future<void> selectOutputDevice(OutputAudioDevice device) {
    throw UnimplementedError('selectOutputDevice');
  }
}

class _PlaceholderFlutterVoximplantCorePlatform
    extends FlutterVoximplantCorePlatform {
  @override
  bool get isBuiltInPlaceholder => true;
}
