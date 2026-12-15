import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_voximplant_core/src/logging_mappers.dart';
import 'package:flutter_voximplant_core/src/logging_types.dart';
import 'package:flutter_voximplant_core/src/pigeon/logging_messages.g.dart';

void main() {
  test('LogLevel round-trip', () {
    for (final level in LogLevel.values) {
      expect(level.toDto().toPublic(), level);
    }
  });

  test('LogRecordDto maps timestamp', () {
    final record = LogRecordDto(
      level: LogLevelDto.info,
      message: 'hello',
      timestamp: 1_700_000_000_000,
    );
    final mapped = record.toPublic();
    expect(mapped.message, 'hello');
    expect(mapped.timestamp.millisecondsSinceEpoch, 1_700_000_000_000);
  });
}
