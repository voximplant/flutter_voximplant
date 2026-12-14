import '../pigeon/video_source_messages.g.dart';
import 'camera_device.dart';
import 'camera_resolution.dart';
import 'video_source_exception.dart';
import 'video_source_state.dart';

CameraResolution cameraResolutionFromDto(CameraResolutionDto dto) {
  return CameraResolution(width: dto.width, height: dto.height);
}

CameraResolutionDto cameraResolutionToDto(CameraResolution resolution) {
  return CameraResolutionDto(
    width: resolution.width,
    height: resolution.height,
  );
}

CameraDeviceType cameraDeviceTypeFromDto(CameraDeviceTypeDto dto) {
  return switch (dto) {
    CameraDeviceTypeDto.front => CameraDeviceType.front,
    CameraDeviceTypeDto.back => CameraDeviceType.back,
    CameraDeviceTypeDto.external => CameraDeviceType.external,
    CameraDeviceTypeDto.unknown => CameraDeviceType.unknown,
  };
}

VideoSourceState videoSourceStateFromDto(VideoSourceStateDto dto) {
  return switch (dto.kind) {
    VideoSourceStateKindDto.idle => const Idle(),
    VideoSourceStateKindDto.started => const Started(),
    VideoSourceStateKindDto.stopped => Stopped(
      reason: videoSourceStopReasonFromDto(dto.stopReason!),
    ),
    VideoSourceStateKindDto.failed => Failed(
      code: videoSourceErrorCodeFromDto(dto.errorCode!),
      message: dto.message,
    ),
  };
}

VideoSourceStopReason videoSourceStopReasonFromDto(
  VideoSourceStopReasonDto dto,
) {
  return switch (dto) {
    VideoSourceStopReasonDto.normal => VideoSourceStopReason.normal,
    VideoSourceStopReasonDto.bySystem => VideoSourceStopReason.bySystem,
    VideoSourceStopReasonDto.internalError =>
      VideoSourceStopReason.internalError,
  };
}

VideoSourceErrorCode videoSourceErrorCodeFromDto(VideoSourceErrorCodeDto dto) {
  return switch (dto) {
    VideoSourceErrorCodeDto.notInitialized =>
      VideoSourceErrorCode.notInitialized,
    VideoSourceErrorCodeDto.cameraError => VideoSourceErrorCode.cameraError,
    VideoSourceErrorCodeDto.cameraNotFound =>
      VideoSourceErrorCode.cameraNotFound,
    VideoSourceErrorCodeDto.permissionRequired =>
      VideoSourceErrorCode.permissionRequired,
    VideoSourceErrorCodeDto.interrupted => VideoSourceErrorCode.interrupted,
    VideoSourceErrorCodeDto.deviceAlreadyUsedByAnotherSession =>
      VideoSourceErrorCode.deviceAlreadyUsedByAnotherSession,
    VideoSourceErrorCodeDto.deviceInUseByAnotherApplication =>
      VideoSourceErrorCode.deviceInUseByAnotherApplication,
    VideoSourceErrorCodeDto.failedToConfigureInput =>
      VideoSourceErrorCode.failedToConfigureInput,
    VideoSourceErrorCodeDto.failedToStart => VideoSourceErrorCode.failedToStart,
    VideoSourceErrorCodeDto.internalError => VideoSourceErrorCode.internalError,
    VideoSourceErrorCodeDto.mediaServicesFailure =>
      VideoSourceErrorCode.mediaServicesFailure,
    VideoSourceErrorCodeDto.mediaServicesWereReset =>
      VideoSourceErrorCode.mediaServicesWereReset,
    VideoSourceErrorCodeDto.outOfMemory => VideoSourceErrorCode.outOfMemory,
  };
}

VideoSourceErrorCode? videoSourceErrorCodeFromHostCode(String? code) {
  if (code == null) {
    return null;
  }
  for (final value in VideoSourceErrorCodeDto.values) {
    if (value.name == code) {
      return videoSourceErrorCodeFromDto(value);
    }
  }
  return VideoSourceErrorCode.internalError;
}
