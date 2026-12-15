import 'package:flutter_voximplant_core_platform_interface/flutter_voximplant_core_platform_interface.dart';

import '../vicore.dart';

final class AudioDeviceManager {
  AudioDeviceManager._();

  /// Shared manager for the process.
  static final AudioDeviceManager instance = AudioDeviceManager._();

  /// Available audio output devices.
  Stream<List<OutputAudioDevice>> get outputDevices {
    VICore.ensurePlatformRegistered();
    return FlutterVoximplantCorePlatform.instance.outputDevices;
  }

  /// Currently selected output device.
  Stream<OutputAudioDevice?> get selectedOutputDevice {
    VICore.ensurePlatformRegistered();
    return FlutterVoximplantCorePlatform.instance.selectedOutputDevice;
  }

  /// Selects [device].
  ///
  /// Throws [AudioDeviceException] when [device] is missing from the current
  /// list, is already selected, or the platform rejects it.
  Future<void> selectOutputDevice(OutputAudioDevice device) {
    VICore.ensurePlatformRegistered();
    return FlutterVoximplantCorePlatform.instance.selectOutputDevice(device);
  }
}
