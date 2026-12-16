package com.voximplant.flutter_voximplant_android

import io.flutter.embedding.engine.plugins.FlutterPlugin

class FlutterVoximplantPlugin : FlutterPlugin {

  private var clientApi: ClientHostApiImpl? = null

  override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    val api = CoreHostApiImpl(binding.applicationContext)
    CoreHostApi.setUp(binding.binaryMessenger, api)
    api.initialize()

    clientApi = ClientHostApiImpl(binding.binaryMessenger)
    ClientHostApi.setUp(binding.binaryMessenger, clientApi)

    val calls = CallsHostApiImpl(binding.binaryMessenger)
    CallsHostApi.setUp(binding.binaryMessenger, calls)
    calls.initialize()
  }

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    CallsHostApi.setUp(binding.binaryMessenger, null)
    ClientHostApi.setUp(binding.binaryMessenger, null)
    clientApi?.dispose()
    clientApi = null
    CoreHostApi.setUp(binding.binaryMessenger, null)
  }
}
