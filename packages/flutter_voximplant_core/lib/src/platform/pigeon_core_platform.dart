import 'package:flutter_voximplant_core_platform_interface/flutter_voximplant_core_platform_interface.dart';

import '../pigeon/core_messages.g.dart';

final class PigeonCorePlatform extends FlutterVoximplantCorePlatform {
  PigeonCorePlatform({CoreHostApi? host}) : _host = host ?? CoreHostApi();

  final CoreHostApi _host;

  Future<void> initialize() => _host.initialize();
}
