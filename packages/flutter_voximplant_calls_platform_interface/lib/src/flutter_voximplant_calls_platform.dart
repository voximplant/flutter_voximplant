import 'package:plugin_platform_interface/plugin_platform_interface.dart';

abstract class FlutterVoximplantCallsPlatform extends PlatformInterface {
  FlutterVoximplantCallsPlatform() : super(token: _token);

  static final Object _token = Object();

  static FlutterVoximplantCallsPlatform _instance =
      _PlaceholderFlutterVoximplantCallsPlatform();

  static FlutterVoximplantCallsPlatform get instance => _instance;

  static set instance(FlutterVoximplantCallsPlatform implementation) {
    PlatformInterface.verifyToken(implementation, _token);
    _instance = implementation;
  }
}

class _PlaceholderFlutterVoximplantCallsPlatform
    extends FlutterVoximplantCallsPlatform {}
