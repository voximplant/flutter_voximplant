package com.voximplant.flutter_voximplant_android

import io.flutter.embedding.engine.plugins.FlutterPlugin

class FlutterVoximplantPlugin : FlutterPlugin {

  override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    val api = CoreHostApiImpl(binding.applicationContext)
    CoreHostApi.setUp(binding.binaryMessenger, api)
    api.initialize()
  }

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    CoreHostApi.setUp(binding.binaryMessenger, null)
  }
}
