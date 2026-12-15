import 'package:flutter_voximplant_calls_platform_interface/flutter_voximplant_calls_platform_interface.dart';

import '../pigeon/calls_messages.g.dart';

final class PigeonCallsPlatform extends FlutterVoximplantCallsPlatform {
  PigeonCallsPlatform({CallsHostApi? host}) : _host = host ?? CallsHostApi();

  final CallsHostApi _host;

  Future<void> initialize() => _host.initialize();
}
