import 'package:flutter_voximplant_core_platform_interface/flutter_voximplant_core_platform_interface.dart';

import '../pigeon/core_messages.g.dart';

OutputAudioDevice outputAudioDeviceFromPigeon(OutputAudioDevicePigeon message) {
  return OutputAudioDevice(
    id: message.id,
    name: message.name,
    type: switch (message.type) {
      AudioDeviceTypePigeon.bluetooth => AudioDeviceType.bluetooth,
      AudioDeviceTypePigeon.earpiece => AudioDeviceType.earpiece,
      AudioDeviceTypePigeon.speaker => AudioDeviceType.speaker,
      AudioDeviceTypePigeon.wiredHeadset => AudioDeviceType.wiredHeadset,
      AudioDeviceTypePigeon.usbHeadset => AudioDeviceType.usbHeadset,
      AudioDeviceTypePigeon.unspecified => AudioDeviceType.unspecified,
    },
  );
}
