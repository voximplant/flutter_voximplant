package com.voximplant.flutter_voximplant_android

import io.flutter.embedding.engine.plugins.FlutterPlugin

class FlutterVoximplantPlugin : FlutterPlugin {
  private var camera: CameraVideoSourceHostApiImpl? = null

  override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    val api = CoreHostApiImpl(binding.applicationContext)
    CoreHostApi.setUp(binding.binaryMessenger, api)
    api.initialize()
    val calls = CallsHostApiImpl()
    CallsHostApi.setUp(binding.binaryMessenger, calls)
    calls.initialize()
    camera = CameraVideoSourceHostApiImpl(binding.binaryMessenger)
    CameraVideoSourceHostApi.setUp(binding.binaryMessenger, camera)
    VideoStreamHostApi.setUp(binding.binaryMessenger, VideoStreamHostApiImpl())
    binding.platformViewRegistry.registerViewFactory(
      VIDEO_VIEW_TYPE,
      VideoViewFactory(binding.binaryMessenger),
    )
  }

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    LocalVideoStreamStore.releaseAll()
    camera?.detach()
    camera = null
    VideoStreamHostApi.setUp(binding.binaryMessenger, null)
    CameraVideoSourceHostApi.setUp(binding.binaryMessenger, null)
    CallsHostApi.setUp(binding.binaryMessenger, null)
    CoreHostApi.setUp(binding.binaryMessenger, null)
  }
}
