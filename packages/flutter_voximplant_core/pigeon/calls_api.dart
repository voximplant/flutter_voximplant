import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/pigeon/calls_messages.g.dart',
    dartPackageName: 'flutter_voximplant_core',
    kotlinOut:
        '../flutter_voximplant_android/android/src/main/kotlin/com/voximplant/flutter_voximplant_android/CallsMessages.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'com.voximplant.flutter_voximplant_android',
      includeErrorClass: false,
    ),
    swiftOut:
        '../flutter_voximplant_darwin/darwin/flutter_voximplant_darwin/Sources/flutter_voximplant_darwin/CallsMessages.g.swift',
    swiftOptions: SwiftOptions(
      includeErrorClass: false,
    ),
  ),
)
@HostApi()
abstract class CallsHostApi {
  void initialize();
}

enum PushExpiredReasonDto {
  unknown,
  sessionTerminated,
  callNotFound,
  answeredElsewhere,
  callAlreadyEnded,
  callNotCreated,
  feedbackPayloadInvalid,
}

@FlutterApi()
abstract class CallsFlutterApi {
  void onPushExpired(String uuid, PushExpiredReasonDto reason);
}
