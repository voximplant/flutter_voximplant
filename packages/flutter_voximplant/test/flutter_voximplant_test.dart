import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_voximplant/flutter_voximplant.dart';

void main() {
  test('export VICore', () {
    expect(VICore, isNotNull);
  });

  test('export VICalls', () {
    expect(VICalls, isNotNull);
  });

  test('export CameraVideoSource type', () {
    expect(CameraVideoSource, isNotNull);
  });
}
