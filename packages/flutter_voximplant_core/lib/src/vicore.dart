import 'package:flutter_voximplant_core_platform_interface/flutter_voximplant_core_platform_interface.dart';

import 'logging.dart';
import 'platform/pigeon_core_platform.dart';

abstract final class VICore {
  VICore._();

  /// SDK logging, file logger, and log record stream.
  static Logging get logging => Logging.instance;

  static bool _usingPigeon = false;

  static void _ensurePigeonPlatform() {
    if (_usingPigeon) {
      return;
    }
    final current = FlutterVoximplantCorePlatform.instance;
    if (!current.isBuiltInPlaceholder) {
      _usingPigeon = true;
      return;
    }
    FlutterVoximplantCorePlatform.instance = PigeonCorePlatform();
    _usingPigeon = true;
  }

  static void ensurePlatformRegistered() {
    _ensurePigeonPlatform();
  }
}
