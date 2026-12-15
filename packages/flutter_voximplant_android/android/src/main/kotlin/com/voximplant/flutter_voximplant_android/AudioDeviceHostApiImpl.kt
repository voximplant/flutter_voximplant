package com.voximplant.flutter_voximplant_android

import com.voximplant.android.sdk.core.audio.AudioDevice
import com.voximplant.android.sdk.core.audio.AudioDeviceListener
import com.voximplant.android.sdk.core.audio.AudioDeviceManager
import com.voximplant.android.sdk.core.audio.AudioDeviceType
import com.voximplant.annotations.InternalVoximplantApi
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

@InternalVoximplantApi
internal class AudioDeviceHostApiImpl(
  private val flutterApi: AudioDeviceFlutterApi,
) : AudioDeviceHostApi, AudioDeviceListener {
  private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
  private var observing = false

  override fun startObserving() {
    if (observing) {
      return
    }
    observing = true
    AudioDeviceManager.addAudioDeviceListener(this)
    emitOutputDevices(AudioDeviceManager.audioDevices)
    emitSelectedOutputDevice(AudioDeviceManager.selectedAudioDevice)
  }

  override suspend fun selectOutputDevice(id: String) {
    val devices = AudioDeviceManager.audioDevices
    val device = devices.find { it.id.toString() == id }
      ?: throw audioDeviceError(
        AudioDeviceErrorCode.NO_SUCH_DEVICE_IN_LIST,
        "Requested audio device does not exist in the current audio device list.",
      )
    if (AudioDeviceManager.selectedAudioDevice?.id?.toString() == id) {
      throw audioDeviceError(
        AudioDeviceErrorCode.DEVICE_ALREADY_ACTIVE,
        "Audio device cannot be activated because it is already in use.",
      )
    }
    AudioDeviceManager.selectAudioDevice(device)
    emitSelectedOutputDevice(device)
  }

  fun dispose() {
    if (observing) {
      AudioDeviceManager.removeAudioDeviceListener(this)
      observing = false
    }
    scope.cancel()
  }

  override fun onAudioDeviceChanged(audioDevice: AudioDevice) {
    emitSelectedOutputDevice(audioDevice)
  }

  override fun onAudioDeviceListChanged(audioDevices: List<AudioDevice>) {
    emitOutputDevices(audioDevices)
    emitSelectedOutputDevice(AudioDeviceManager.selectedAudioDevice)
  }

  private fun emitOutputDevices(audioDevices: List<AudioDevice>) {
    val devices = audioDevices.map { it.toPigeon() }
    scope.launch {
      flutterApi.onOutputDevicesChanged(devices)
    }
  }

  private fun emitSelectedOutputDevice(audioDevice: AudioDevice?) {
    val device = audioDevice?.toPigeon()
    scope.launch {
      flutterApi.onSelectedOutputDeviceChanged(device)
    }
  }
}

private enum class AudioDeviceErrorCode(val code: String) {
  NO_SUCH_DEVICE_IN_LIST("noSuchDeviceInList"),
  DEVICE_ALREADY_ACTIVE("deviceAlreadyActive"),
}

private fun audioDeviceError(code: AudioDeviceErrorCode, message: String): FlutterError {
  return FlutterError(code.code, message, null)
}

private fun AudioDevice.toPigeon(): OutputAudioDevicePigeon {
  val pigeonType = when (type) {
    AudioDeviceType.Bluetooth -> AudioDeviceTypePigeon.BLUETOOTH
    AudioDeviceType.Earpiece -> AudioDeviceTypePigeon.EARPIECE
    AudioDeviceType.Speaker -> AudioDeviceTypePigeon.SPEAKER
    AudioDeviceType.WiredHeadset -> AudioDeviceTypePigeon.WIRED_HEADSET
    AudioDeviceType.Usb -> AudioDeviceTypePigeon.USB_HEADSET
  }
  return OutputAudioDevicePigeon(
    id = id.toString(),
    name = name,
    type = pigeonType,
  )
}
