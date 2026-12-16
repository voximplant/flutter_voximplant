import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/pigeon/calls_messages.g.dart',
    dartPackageName: 'flutter_voximplant_calls',
    kotlinOut:
        '../flutter_voximplant_android/android/src/main/kotlin/com/voximplant/flutter_voximplant_android/CallsMessages.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'com.voximplant.flutter_voximplant_android',
      includeErrorClass: false,
    ),
    swiftOut:
        '../flutter_voximplant_darwin/darwin/flutter_voximplant_darwin/Sources/flutter_voximplant_darwin/CallsMessages.g.swift',
    swiftOptions: SwiftOptions(includeErrorClass: false),
  ),
)
enum CallDirectionDto { incoming, outgoing }

class CallSettingsDto {
  CallSettingsDto({
    this.customData,
    this.extraHeaders,
    required this.callKitSupport,
  });

  String? customData;
  Map<String, String>? extraHeaders;
  bool callKitSupport;
}

class CallDto {
  CallDto({
    required this.id,
    required this.direction,
    required this.destination,
  });

  String id;
  CallDirectionDto direction;
  String destination;
}

enum CallDisconnectReasonDto {
  answeredElsewhere,
  connectionLost,
  localEnded,
  remoteEnded,
}

@HostApi()
abstract class CallsHostApi {
  void initialize();

  CallDto create(String destination, CallSettingsDto settings);

  void start(String callId);

  void hangup(String callId, Map<String, String>? headers);
}

@FlutterApi()
abstract class CallsFlutterApi {
  void onCallConnecting(String callId);

  void onCallRinging(String callId, Map<String, String>? headers);

  void onCallRingingEnded(String callId);

  void onCallConnected(
    String callId,
    bool withVideo,
    Map<String, String>? headers,
  );

  void onCallReconnecting(String callId);

  void onCallReconnected(String callId, bool withVideo);

  void onCallDisconnecting(String callId);

  void onCallDisconnected(
    String callId,
    CallDisconnectReasonDto reason,
    Map<String, String>? headers,
  );

  void onCallFailed(
    String callId,
    int code,
    String message,
    Map<String, String>? headers,
  );
}
