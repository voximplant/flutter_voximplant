import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/pigeon/core_messages.g.dart',
    dartPackageName: 'flutter_voximplant_core',
    kotlinOut:
        '../flutter_voximplant_android/android/src/main/kotlin/com/voximplant/flutter_voximplant_android/CoreMessages.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'com.voximplant.flutter_voximplant_android',
    ),
    swiftOut:
        '../flutter_voximplant_darwin/darwin/flutter_voximplant_darwin/Sources/flutter_voximplant_darwin/CoreMessages.g.swift',
  ),
)
@HostApi()
abstract class CoreHostApi {
  void initialize();
}

enum AudioDeviceTypePigeon {
  bluetooth,
  earpiece,
  speaker,
  wiredHeadset,
  usbHeadset,
  unspecified,
}

class OutputAudioDevicePigeon {
  OutputAudioDevicePigeon({
    required this.id,
    required this.name,
    required this.type,
  });

  String id;
  String name;
  AudioDeviceTypePigeon type;
}

@HostApi()
abstract class AudioDeviceHostApi {
  void startObserving();

  @async
  void selectOutputDevice(String id);
}

@FlutterApi()
abstract class AudioDeviceFlutterApi {
  void onOutputDevicesChanged(List<OutputAudioDevicePigeon> devices);

  void onSelectedOutputDeviceChanged(OutputAudioDevicePigeon? device);
}
