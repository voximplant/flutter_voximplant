import 'package:flutter_voximplant_calls_platform_interface/flutter_voximplant_calls_platform_interface.dart';

import 'platform/pigeon_calls_platform.dart';

abstract final class VICalls {
  VICalls._();

  static bool _usingPigeon = false;

  static void _ensurePigeonPlatform() {
    if (_usingPigeon) {
      return;
    }
    FlutterVoximplantCallsPlatform.instance = PigeonCallsPlatform();
    _usingPigeon = true;
  }

  static void ensurePlatformRegistered() {
    _ensurePigeonPlatform();
  }
}
