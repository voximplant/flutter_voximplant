import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_voximplant_calls/src/pigeon/video_source_messages.g.dart';
import 'package:flutter_voximplant_calls/src/video/calls_pigeon_mapping.dart';
import 'package:flutter_voximplant_calls/src/video/video_source_exception.dart';
import 'package:flutter_voximplant_calls/src/video/video_source_state.dart';

void main() {
  test('maps idle dto', () {
    final state = videoSourceStateFromDto(
      VideoSourceStateDto(kind: VideoSourceStateKindDto.idle),
    );
    expect(state, isA<Idle>());
  });

  test('maps failed dto', () {
    final state = videoSourceStateFromDto(
      VideoSourceStateDto(
        kind: VideoSourceStateKindDto.failed,
        errorCode: VideoSourceErrorCodeDto.permissionRequired,
        message: 'denied',
      ),
    );
    expect(state, isA<Failed>());
    final failed = state as Failed;
    expect(failed.code, VideoSourceErrorCode.permissionRequired);
    expect(failed.message, 'denied');
  });

  test('maps host error code by name', () {
    expect(
      videoSourceErrorCodeFromHostCode('cameraNotFound'),
      VideoSourceErrorCode.cameraNotFound,
    );
  });
}
