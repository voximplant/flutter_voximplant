import 'package:plugin_platform_interface/plugin_platform_interface.dart';

abstract class FlutterVoximplantCorePlatform extends PlatformInterface {
  FlutterVoximplantCorePlatform() : super(token: _token);

  static final Object _token = Object();

  static FlutterVoximplantCorePlatform _instance =
      _PlaceholderFlutterVoximplantCorePlatform();

  static FlutterVoximplantCorePlatform get instance => _instance;

  static set instance(FlutterVoximplantCorePlatform implementation) {
    PlatformInterface.verifyToken(implementation, _token);
    _instance = implementation;
  }

  bool get isBuiltInPlaceholder => false;
}

class _PlaceholderFlutterVoximplantCorePlatform
    extends FlutterVoximplantCorePlatform {
  @override
  bool get isBuiltInPlaceholder => true;
}
