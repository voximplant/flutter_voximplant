import 'camera_resolution.dart';

/// Class that represents a camera device.
abstract class CameraDevice {
  /// Camera device id.
  String get id;

  /// Camera device type.
  CameraDeviceType get type;

  /// Camera device resolution.
  Stream<CameraResolution> get resolution;
}

/// Enum that represents camera device types.
enum CameraDeviceType {
  /// Front camera.
  front,

  /// Back camera.
  back,

  /// Extenally connected camera.
  external,

  /// Device type associated with an unknown or uninitialized camera device.
  unknown,
}
