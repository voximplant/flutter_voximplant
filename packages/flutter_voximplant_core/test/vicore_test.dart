import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_voximplant_core/flutter_voximplant_core.dart';
import 'package:flutter_voximplant_core_platform_interface/flutter_voximplant_core_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('placeholder platform is default', () {
    expect(FlutterVoximplantCorePlatform.instance.isBuiltInPlaceholder, isTrue);
  });

  test('ensurePlatformRegistered swaps pigeon implementation', () {
    VICore.ensurePlatformRegistered();
    expect(
      FlutterVoximplantCorePlatform.instance.isBuiltInPlaceholder,
      isFalse,
    );
  });
}
