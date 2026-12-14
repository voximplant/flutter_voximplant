import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/pigeon/video_stream_messages.g.dart',
    dartPackageName: 'flutter_voximplant_calls',
    kotlinOut:
        '../flutter_voximplant_android/android/src/main/kotlin/com/voximplant/flutter_voximplant_android/VideoStreamMessages.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'com.voximplant.flutter_voximplant_android',
      includeErrorClass: false,
    ),
    swiftOut:
        '../flutter_voximplant_darwin/darwin/flutter_voximplant_darwin/Sources/flutter_voximplant_darwin/VideoStreamMessages.g.swift',
    swiftOptions: SwiftOptions(includeErrorClass: false),
  ),
)
@HostApi()
abstract class VideoStreamHostApi {
  String createLocalVideoStream();

  void releaseLocalVideoStream(String id);
}
