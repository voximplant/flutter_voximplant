/// Kind of an [OutputAudioDevice].
enum AudioDeviceType {
  /// Bluetooth headset.
  bluetooth,

  /// Built-in earpiece.
  earpiece,

  /// Built-in loudspeaker.
  speaker,

  /// Wired headset.
  wiredHeadset,

  /// USB headset.
  usbHeadset,

  /// Output device whose route kind is not exposed.
  unspecified,
}

/// An audio capture or playback device.
sealed class AudioDevice {
  /// Creates a device with the given [id] and [name].
  const AudioDevice({required this.id, required this.name});

  /// Stable identifier of this device.
  final String id;

  /// Human-readable device name.
  final String name;
}

/// An audio output device.
final class OutputAudioDevice extends AudioDevice {
  /// Creates an output device.
  const OutputAudioDevice({
    required super.id,
    required super.name,
    required this.type,
  });

  /// Kind of this output route.
  final AudioDeviceType type;

  @override
  bool operator ==(Object other) =>
      other is OutputAudioDevice &&
      other.id == id &&
      other.name == name &&
      other.type == type;

  @override
  int get hashCode => Object.hash(id, name, type);

  @override
  String toString() => 'OutputAudioDevice(id: $id, name: $name, type: $type)';
}

/// Failure while selecting an audio device.
enum AudioDeviceError {
  /// The requested device is not in the current list.
  noSuchDeviceInList,

  /// The requested device is already selected.
  deviceAlreadyActive,

  /// The platform cannot activate this device.
  unsupportedDevice,

  /// The platform failed for another reason.
  internalError,
}

/// Thrown when selecting an audio device fails.
class AudioDeviceException implements Exception {
  /// Creates an exception with [code] and an optional [message].
  AudioDeviceException(this.code, {this.message});

  /// Reason the selection failed.
  final AudioDeviceError code;

  /// Platform message, when one is available.
  final String? message;

  @override
  String toString() {
    final details = message;
    if (details == null || details.isEmpty) {
      return 'AudioDeviceException($code)';
    }
    return 'AudioDeviceException($code): $details';
  }
}
