import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_voximplant_calls/flutter_voximplant_calls.dart';
import 'package:flutter_voximplant_calls/src/platform/pigeon_calls_platform.dart';
import 'package:flutter_voximplant_calls_platform_interface/flutter_voximplant_calls_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('default platform is not pigeon', () {
    expect(
      FlutterVoximplantCallsPlatform.instance,
      isNot(isA<PigeonCallsPlatform>()),
    );
  });

  test('ensurePlatformRegistered swaps pigeon implementation', () {
    VICalls.ensurePlatformRegistered();
    expect(FlutterVoximplantCallsPlatform.instance, isA<PigeonCallsPlatform>());
  });
}
