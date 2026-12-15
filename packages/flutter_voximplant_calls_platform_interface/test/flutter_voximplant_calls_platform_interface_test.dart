import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_voximplant_calls_platform_interface/flutter_voximplant_calls_platform_interface.dart';

class _FakeCallsPlatform extends FlutterVoximplantCallsPlatform {}

void main() {
  test('instance can be replaced', () {
    final fake = _FakeCallsPlatform();
    FlutterVoximplantCallsPlatform.instance = fake;
    expect(FlutterVoximplantCallsPlatform.instance, same(fake));
  });
}
