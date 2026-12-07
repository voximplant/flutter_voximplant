import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_voximplant_core_platform_interface/flutter_voximplant_core_platform_interface.dart';

import '../audio/audio_device_pigeon_mapping.dart';
import '../pigeon/core_messages.g.dart';

final class PigeonCorePlatform extends FlutterVoximplantCorePlatform {
  PigeonCorePlatform({CoreHostApi? host, AudioDeviceHostApi? audioDevices})
    : _host = host ?? CoreHostApi(),
      _audioDevices = audioDevices ?? AudioDeviceHostApi();

  final CoreHostApi _host;
  final AudioDeviceHostApi _audioDevices;
  final _outputDevices = _LatestValueStream<List<OutputAudioDevice>>();
  final _selectedOutputDevice = _LatestValueStream<OutputAudioDevice?>();
  var _audioObserving = false;

  Future<void> initialize() => _host.initialize();

  @override
  Stream<List<OutputAudioDevice>> get outputDevices {
    if (defaultTargetPlatform == TargetPlatform.macOS) {
      return Stream.value(const []);
    }
    _ensureAudioObserving();
    return _outputDevices.stream;
  }

  @override
  Stream<OutputAudioDevice?> get selectedOutputDevice {
    if (defaultTargetPlatform == TargetPlatform.macOS) {
      return Stream.value(null);
    }
    _ensureAudioObserving();
    return _selectedOutputDevice.stream;
  }

  @override
  Future<void> selectOutputDevice(OutputAudioDevice device) async {
    if (defaultTargetPlatform == TargetPlatform.macOS) {
      throw AudioDeviceException(
        AudioDeviceError.unsupportedDevice,
        message: 'Selecting an audio device is unavailable on macOS.',
      );
    }
    _ensureAudioObserving();
    try {
      await _audioDevices.selectOutputDevice(device.id);
    } on PlatformException catch (error) {
      throw AudioDeviceException(
        _audioDeviceError(error.code),
        message: error.message,
      );
    }
  }

  void _ensureAudioObserving() {
    if (_audioObserving) {
      return;
    }
    _audioObserving = true;
    AudioDeviceFlutterApi.setUp(_AudioDeviceEvents(this));
    unawaited(
      _audioDevices.startObserving().then<void>(
        (_) {},
        onError: (Object error, StackTrace stackTrace) {
          _outputDevices.addError(error, stackTrace);
          _selectedOutputDevice.addError(error, stackTrace);
        },
      ),
    );
  }
}

final class _AudioDeviceEvents implements AudioDeviceFlutterApi {
  _AudioDeviceEvents(this._platform);

  final PigeonCorePlatform _platform;

  @override
  void onOutputDevicesChanged(List<OutputAudioDevicePigeon> devices) {
    _platform._outputDevices.add([
      for (final device in devices) outputAudioDeviceFromPigeon(device),
    ]);
  }

  @override
  void onSelectedOutputDeviceChanged(OutputAudioDevicePigeon? device) {
    _platform._selectedOutputDevice.add(
      device == null ? null : outputAudioDeviceFromPigeon(device),
    );
  }
}

final class _LatestValueStream<T> {
  final _controller = StreamController<T>.broadcast();
  T? _latest;
  var _hasLatest = false;

  void add(T value) {
    _latest = value;
    _hasLatest = true;
    if (!_controller.isClosed) {
      _controller.add(value);
    }
  }

  void addError(Object error, [StackTrace? stackTrace]) {
    if (!_controller.isClosed) {
      _controller.addError(error, stackTrace);
    }
  }

  Stream<T> get stream {
    return Stream<T>.multi((listener) {
      if (_hasLatest) {
        listener.add(_latest as T);
      }
      final subscription = _controller.stream.listen(
        listener.add,
        onError: listener.addError,
        onDone: listener.close,
      );
      listener.onCancel = subscription.cancel;
    });
  }
}

AudioDeviceError _audioDeviceError(String code) {
  for (final error in AudioDeviceError.values) {
    if (error.name == code) {
      return error;
    }
  }
  return AudioDeviceError.internalError;
}
