part of 'video_source.dart';

/// lass that represents a video source that captures frames from the device's camera.
abstract class CameraVideoSource implements VideoSource {
  static CameraVideoSource? _shared;

  static CameraVideoSource get shared {
    VICalls.ensurePlatformRegistered();
    return _shared ??= PigeonCameraVideoSource();
  }

  /// Stream of available camera devices.
  Stream<List<CameraDevice>> get cameraDevices;

  /// Stream of the camera device that will be used for capture.
  Stream<CameraDevice?> get selectedCameraDevice;

  /// Selects [device] for capture. Throws [VideoSourceException] when the platform rejects the selection.
  Future<void> selectCameraDevice(CameraDevice device);

  /// Resolution requested for capture. The default value is [CameraResolution.medium].
  CameraResolution get preferredResolution;

  /// Changes the preferrred camera resolution.
  Future<void> setPreferredResolution(CameraResolution resolution);

  /// Stream of the video source state.
  @override
  Stream<VideoSourceState> get state;
}
