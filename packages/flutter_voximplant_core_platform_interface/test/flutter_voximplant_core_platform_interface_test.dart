import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_voximplant_core_platform_interface/flutter_voximplant_core_platform_interface.dart';

void main() {
  test('default instance is placeholder', () {
    expect(
      FlutterVoximplantCorePlatform.instance.isBuiltInPlaceholder,
      isTrue,
    );
  });
}
