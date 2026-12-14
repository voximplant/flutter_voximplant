import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/pigeon/video_source_messages.g.dart',
    dartPackageName: 'flutter_voximplant_calls',
    kotlinOut:
        '../flutter_voximplant_android/android/src/main/kotlin/com/voximplant/flutter_voximplant_android/VideoSourceMessages.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'com.voximplant.flutter_voximplant_android',
      includeErrorClass: false,
    ),
    swiftOut:
        '../flutter_voximplant_darwin/darwin/flutter_voximplant_darwin/Sources/flutter_voximplant_darwin/VideoSourceMessages.g.swift',
    swiftOptions: SwiftOptions(includeErrorClass: false),
  ),
)
enum CameraDeviceTypeDto { front, back, external, unknown }

enum VideoSourceStateKindDto { idle, started, stopped, failed }

enum VideoSourceStopReasonDto { normal, bySystem, internalError }

enum VideoScaleTypeDto { fit, fill }

enum VideoSourceErrorCodeDto {
  notInitialized,
  cameraError,
  cameraNotFound,
  permissionRequired,
  interrupted,
  deviceAlreadyUsedByAnotherSession,
  deviceInUseByAnotherApplication,
  failedToConfigureInput,
  failedToStart,
  internalError,
  mediaServicesFailure,
  mediaServicesWereReset,
  outOfMemory,
}

class CameraResolutionDto {
  CameraResolutionDto({required this.width, required this.height});

  int width;
  int height;
}

class CameraDeviceDto {
  CameraDeviceDto({required this.id, required this.type, this.resolution});

  String id;
  CameraDeviceTypeDto type;
  CameraResolutionDto? resolution;
}

class VideoSourceStateDto {
  VideoSourceStateDto({
    required this.kind,
    this.stopReason,
    this.errorCode,
    this.message,
  });

  VideoSourceStateKindDto kind;
  VideoSourceStopReasonDto? stopReason;
  VideoSourceErrorCodeDto? errorCode;
  String? message;
}

@HostApi()
abstract class CameraVideoSourceHostApi {
  VideoSourceStateDto getVideoSourceState();

  List<CameraDeviceDto> getCameraDevices();

  String? getSelectedCameraDeviceId();

  CameraResolutionDto getPreferredResolution();

  @async
  void selectCameraDevice(String deviceId);

  void setPreferredResolution(CameraResolutionDto resolution);
}

@HostApi()
abstract class VideoViewHostApi {
  void setStream(String streamId);

  void setScaleType(VideoScaleTypeDto scale);
}

@FlutterApi()
abstract class CameraVideoSourceFlutterApi {
  void onVideoSourceStateChanged(VideoSourceStateDto state);

  void onCameraDevicesChanged(List<CameraDeviceDto> devices);

  void onSelectedCameraDeviceIdChanged(String? deviceId);

  void onCameraDeviceResolutionChanged(
    String deviceId,
    CameraResolutionDto resolution,
  );
}
