package com.voximplant.flutter_voximplant_android

import io.flutter.embedding.engine.plugins.FlutterPlugin

class FlutterVoximplantPlugin : FlutterPlugin {
  private var coreHost: CoreHostApiImpl? = null

  override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    val context = binding.applicationContext
    val messenger = binding.binaryMessenger

    val core = CoreHostApiImpl(context, messenger)
    coreHost = core
    CoreHostApi.setUp(messenger, core)
    LoggingHostApi.setUp(messenger, core.logging)
    core.initialize()
  }

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    val messenger = binding.binaryMessenger
    coreHost?.dispose()
    coreHost = null
    CoreHostApi.setUp(messenger, null)
    LoggingHostApi.setUp(messenger, null)
  }
}
