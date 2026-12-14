package com.voximplant.flutter_voximplant_android

import com.voximplant.android.sdk.calls.video.CameraVideoSource
import com.voximplant.android.sdk.calls.video.VideoSource
import io.flutter.plugin.common.BinaryMessenger
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch

internal class CameraVideoSourceHostApiImpl(
  binaryMessenger: BinaryMessenger,
) : CameraVideoSourceHostApi {

  private val job = SupervisorJob()
  private val scope = CoroutineScope(job + Dispatchers.Main.immediate)
  private val flutterApi = CameraVideoSourceFlutterApi(binaryMessenger)
  private var videoSourceState: VideoSourceStateDto = idleStateDto()

  private val eventsListener = object : VideoSource.EventsListener {
    override fun onStart() {
      updateState(startedStateDto())
    }

    override fun onStop(reason: VideoSource.StopReason) {
      updateState(stoppedStateDto(reason))
      pushDeviceSnapshots()
    }

    override fun onError(error: VideoSource.Error) {
      updateState(failedStateDto(error))
    }
  }

  init {
    CameraVideoSource.addListener(eventsListener)
  }

  fun detach() {
    CameraVideoSource.removeListener(eventsListener)
    job.cancel()
  }

  override fun getVideoSourceState(): VideoSourceStateDto = videoSourceState

  override fun getCameraDevices(): List<CameraDeviceDto> {
    return CameraVideoSource.cameraDevices.map(::cameraDeviceDto)
  }

  override fun getSelectedCameraDeviceId(): String? {
    return CameraVideoSource.currentCameraDevice?.id
  }

  override fun getPreferredResolution(): CameraResolutionDto {
    val resolution = CameraVideoSource.preferredResolution
    return CameraResolutionDto(
      width = resolution.width.toLong(),
      height = resolution.height.toLong(),
    )
  }

  override suspend fun selectCameraDevice(deviceId: String) {
    val device = CameraVideoSource.cameraDevices.firstOrNull { it.id == deviceId }
      ?: throw FlutterError(
        "cameraNotFound",
        "Camera device not found: $deviceId",
        null,
      )
    CameraVideoSource.selectCameraDevice(device)
    pushDeviceSnapshots()
  }

  override fun setPreferredResolution(resolution: CameraResolutionDto) {
    val native = com.voximplant.android.sdk.calls.video.CameraResolution(
      width = resolution.width.toInt(),
      height = resolution.height.toInt(),
    )
    CameraVideoSource.setPreferredResolution(native)
    pushDeviceSnapshots()
  }

  private fun updateState(state: VideoSourceStateDto) {
    videoSourceState = state
    scope.launch { flutterApi.onVideoSourceStateChanged(state) }
  }

  private fun pushDeviceSnapshots() {
    val devices = getCameraDevices()
    val selected = getSelectedCameraDeviceId()
    scope.launch {
      flutterApi.onCameraDevicesChanged(devices)
      flutterApi.onSelectedCameraDeviceIdChanged(selected)
      for (device in CameraVideoSource.cameraDevices) {
        val dto = cameraDeviceDto(device)
        dto.resolution?.let { resolution ->
          flutterApi.onCameraDeviceResolutionChanged(device.id, resolution)
        }
      }
    }
  }
}
