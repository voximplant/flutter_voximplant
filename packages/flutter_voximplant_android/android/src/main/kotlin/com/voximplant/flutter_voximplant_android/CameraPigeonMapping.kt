package com.voximplant.flutter_voximplant_android

import com.voximplant.android.sdk.calls.video.CameraDevice
import com.voximplant.android.sdk.calls.video.CameraDeviceType
import com.voximplant.android.sdk.calls.video.CameraResolution
import com.voximplant.android.sdk.calls.video.VideoSource

internal fun cameraDeviceDto(device: CameraDevice): CameraDeviceDto {
  return CameraDeviceDto(
    id = device.id,
    type = cameraDeviceTypeDto(device.type),
    resolution = cameraResolutionDto(device.resolution),
  )
}

private fun cameraResolutionDto(resolution: CameraResolution): CameraResolutionDto {
  return CameraResolutionDto(
    width = resolution.width.toLong(),
    height = resolution.height.toLong(),
  )
}

private fun cameraDeviceTypeDto(type: CameraDeviceType): CameraDeviceTypeDto {
  return when (type) {
    CameraDeviceType.Front -> CameraDeviceTypeDto.FRONT
    CameraDeviceType.Back -> CameraDeviceTypeDto.BACK
    CameraDeviceType.Unknown -> CameraDeviceTypeDto.UNKNOWN
  }
}

internal fun stopReasonDto(reason: VideoSource.StopReason): VideoSourceStopReasonDto {
  return when (reason) {
    VideoSource.StopReason.Normal -> VideoSourceStopReasonDto.NORMAL
    VideoSource.StopReason.BySystem -> VideoSourceStopReasonDto.BY_SYSTEM
    VideoSource.StopReason.InternalError -> VideoSourceStopReasonDto.INTERNAL_ERROR
  }
}

internal fun errorCodeDto(error: VideoSource.Error): VideoSourceErrorCodeDto {
  return when (error) {
    is VideoSource.Error.NotInitialized -> VideoSourceErrorCodeDto.NOT_INITIALIZED
    is VideoSource.Error.CameraNotFound -> VideoSourceErrorCodeDto.CAMERA_NOT_FOUND
    is VideoSource.Error.CameraPermissionRequired ->
      VideoSourceErrorCodeDto.PERMISSION_REQUIRED
    is VideoSource.Error.Interrupted -> VideoSourceErrorCodeDto.INTERRUPTED
    is VideoSource.Error.CameraError -> VideoSourceErrorCodeDto.CAMERA_ERROR
    else -> VideoSourceErrorCodeDto.CAMERA_ERROR
  }
}

internal fun idleStateDto(): VideoSourceStateDto {
  return VideoSourceStateDto(kind = VideoSourceStateKindDto.IDLE)
}

internal fun startedStateDto(): VideoSourceStateDto {
  return VideoSourceStateDto(kind = VideoSourceStateKindDto.STARTED)
}

internal fun stoppedStateDto(reason: VideoSource.StopReason): VideoSourceStateDto {
  return VideoSourceStateDto(
    kind = VideoSourceStateKindDto.STOPPED,
    stopReason = stopReasonDto(reason),
  )
}

internal fun failedStateDto(
  error: VideoSource.Error,
): VideoSourceStateDto {
  return VideoSourceStateDto(
    kind = VideoSourceStateKindDto.FAILED,
    errorCode = errorCodeDto(error),
    message = error.message,
  )
}