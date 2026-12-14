import 'dart:async';

import 'camera_device.dart';
import 'camera_resolution.dart';
import 'calls_pigeon_mapping.dart';
import '../pigeon/video_source_messages.g.dart';

final class PigeonCameraDevice implements CameraDevice {
  PigeonCameraDevice({
    required this.id,
    required this.type,
    CameraResolution? resolution,
  }) : _resolutionController = StreamController<CameraResolution>.broadcast() {
    if (resolution != null) {
      _resolutionController.add(resolution);
    }
  }

  factory PigeonCameraDevice.fromDto(CameraDeviceDto dto) {
    return PigeonCameraDevice(
      id: dto.id,
      type: cameraDeviceTypeFromDto(dto.type),
      resolution: dto.resolution == null
          ? null
          : cameraResolutionFromDto(dto.resolution!),
    );
  }

  @override
  final String id;

  @override
  final CameraDeviceType type;

  final StreamController<CameraResolution> _resolutionController;

  @override
  Stream<CameraResolution> get resolution => _resolutionController.stream;

  void pushResolution(CameraResolution resolution) {
    if (!_resolutionController.isClosed) {
      _resolutionController.add(resolution);
    }
  }

  void close() {
    _resolutionController.close();
  }
}
