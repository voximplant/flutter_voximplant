import 'dart:async';

import 'package:flutter/services.dart';

import '../pigeon/video_source_messages.g.dart';
import 'calls_pigeon_mapping.dart';
import 'camera_device.dart';
import 'camera_resolution.dart';
import 'camera_video_source.dart';
import 'pigeon_camera_device.dart';
import 'video_source_exception.dart';
import 'video_source_state.dart';

final class PigeonCameraVideoSource implements CameraVideoSource {
  PigeonCameraVideoSource({CameraVideoSourceHostApi? host})
    : _host = host ?? CameraVideoSourceHostApi() {
    CameraVideoSourceFlutterApi.setUp(_FlutterHandler(this));
    unawaited(_refreshFromHost());
  }

  final CameraVideoSourceHostApi _host;

  VideoSourceState _state = const Idle();
  List<PigeonCameraDevice> _devices = const [];
  PigeonCameraDevice? _selectedDevice;
  CameraResolution _preferredResolution = CameraResolution.medium;

  final StreamController<VideoSourceState> _stateController =
      StreamController<VideoSourceState>.broadcast();
  final StreamController<List<CameraDevice>> _devicesController =
      StreamController<List<CameraDevice>>.broadcast();
  final StreamController<CameraDevice?> _selectedController =
      StreamController<CameraDevice?>.broadcast();

  @override
  CameraResolution get preferredResolution => _preferredResolution;

  @override
  Stream<VideoSourceState> get state =>
      _replay(_state, _stateController.stream);

  @override
  Stream<List<CameraDevice>> get cameraDevices =>
      _replay(_devices, _devicesController.stream);

  @override
  Stream<CameraDevice?> get selectedCameraDevice =>
      _replay(_selectedDevice, _selectedController.stream);

  @override
  Future<void> selectCameraDevice(CameraDevice device) {
    return _invokeVoid(() => _host.selectCameraDevice(device.id));
  }

  @override
  Future<void> setPreferredResolution(CameraResolution resolution) async {
    await _invokeVoid(
      () => _host.setPreferredResolution(cameraResolutionToDto(resolution)),
    );
    _preferredResolution = resolution;
  }

  Future<void> _refreshFromHost() async {
    try {
      final results = await Future.wait<Object?>([
        _host.getVideoSourceState(),
        _host.getCameraDevices(),
        _host.getSelectedCameraDeviceId(),
        _host.getPreferredResolution(),
      ]);
      _applyState(videoSourceStateFromDto(results[0]! as VideoSourceStateDto));
      _applyDevices((results[1]! as List<CameraDeviceDto>));
      _applySelectedId(results[2] as String?);
      _preferredResolution = cameraResolutionFromDto(
        results[3]! as CameraResolutionDto,
      );
    } on PlatformException catch (error) {
      _applyState(
        Failed(
          code:
              videoSourceErrorCodeFromHostCode(error.code) ??
              VideoSourceErrorCode.internalError,
          message: error.message,
        ),
      );
    }
  }

  void _onVideoSourceStateChanged(VideoSourceStateDto dto) {
    _applyState(videoSourceStateFromDto(dto));
  }

  void _onCameraDevicesChanged(List<CameraDeviceDto> dtos) {
    _applyDevices(dtos);
  }

  void _onSelectedCameraDeviceIdChanged(String? deviceId) {
    _applySelectedId(deviceId);
  }

  void _onCameraDeviceResolutionChanged(
    String deviceId,
    CameraResolutionDto resolution,
  ) {
    final device = _deviceById(deviceId);
    device?.pushResolution(cameraResolutionFromDto(resolution));
  }

  void _applyState(VideoSourceState state) {
    _state = state;
    _stateController.add(state);
  }

  void _applyDevices(List<CameraDeviceDto> dtos) {
    final previous = {for (final device in _devices) device.id: device};
    final next = <PigeonCameraDevice>[];
    final kept = <String>{};
    for (final dto in dtos) {
      final type = cameraDeviceTypeFromDto(dto.type);
      final existing = previous[dto.id];
      if (existing != null && existing.type == type) {
        final resolution = dto.resolution;
        if (resolution != null) {
          existing.pushResolution(cameraResolutionFromDto(resolution));
        }
        next.add(existing);
        kept.add(existing.id);
      } else {
        existing?.close();
        next.add(PigeonCameraDevice.fromDto(dto));
        kept.add(dto.id);
      }
    }
    for (final device in _devices) {
      if (!kept.contains(device.id)) {
        device.close();
      }
    }
    _devices = List.unmodifiable(next);
    _devicesController.add(_devices);
    final selectedId = _selectedDevice?.id;
    if (selectedId != null) {
      final selected = _deviceById(selectedId);
      if (!identical(selected, _selectedDevice)) {
        _selectedDevice = selected;
        _selectedController.add(_selectedDevice);
      }
    }
  }

  void _applySelectedId(String? deviceId) {
    _selectedDevice = deviceId == null ? null : _deviceById(deviceId);
    _selectedController.add(_selectedDevice);
  }

  PigeonCameraDevice? _deviceById(String id) {
    for (final device in _devices) {
      if (device.id == id) {
        return device;
      }
    }
    return null;
  }

  Future<void> _invokeVoid(Future<void> Function() action) async {
    try {
      await action();
    } on PlatformException catch (error) {
      throw VideoSourceException(
        videoSourceErrorCodeFromHostCode(error.code) ??
            VideoSourceErrorCode.internalError,
        message: error.message,
      );
    }
  }

  Stream<T> _replay<T>(T seed, Stream<T> updates) {
    return Stream<T>.multi((controller) {
      controller.add(seed);
      final subscription = updates.listen(
        controller.add,
        onError: controller.addError,
      );
      controller.onCancel = subscription.cancel;
    });
  }
}

final class _FlutterHandler extends CameraVideoSourceFlutterApi {
  _FlutterHandler(this._source);

  final PigeonCameraVideoSource _source;

  @override
  void onCameraDeviceResolutionChanged(
    String deviceId,
    CameraResolutionDto resolution,
  ) {
    _source._onCameraDeviceResolutionChanged(deviceId, resolution);
  }

  @override
  void onCameraDevicesChanged(List<CameraDeviceDto> devices) {
    _source._onCameraDevicesChanged(devices);
  }

  @override
  void onSelectedCameraDeviceIdChanged(String? deviceId) {
    _source._onSelectedCameraDeviceIdChanged(deviceId);
  }

  @override
  void onVideoSourceStateChanged(VideoSourceStateDto state) {
    _source._onVideoSourceStateChanged(state);
  }
}
