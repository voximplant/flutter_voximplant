@file:OptIn(InternalVoximplantApi::class)

package com.voximplant.flutter_voximplant_android

import com.voximplant.annotations.InternalVoximplantApi
import io.flutter.embedding.engine.plugins.FlutterPlugin

class FlutterVoximplantPlugin : FlutterPlugin {
  private var audioDevices: AudioDeviceHostApiImpl? = null

  override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    val api = CoreHostApiImpl(binding.applicationContext)
    CoreHostApi.setUp(binding.binaryMessenger, api)
    api.initialize()

    val audioDevices = AudioDeviceHostApiImpl(
      AudioDeviceFlutterApi(binding.binaryMessenger),
    )
    this.audioDevices = audioDevices
    AudioDeviceHostApi.setUp(binding.binaryMessenger, audioDevices)
  }

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    audioDevices?.dispose()
    audioDevices = null
    AudioDeviceHostApi.setUp(binding.binaryMessenger, null)
    CoreHostApi.setUp(binding.binaryMessenger, null)
  }
}
