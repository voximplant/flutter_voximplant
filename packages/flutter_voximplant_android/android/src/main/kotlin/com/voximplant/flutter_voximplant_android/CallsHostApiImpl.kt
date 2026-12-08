package com.voximplant.flutter_voximplant_android

import com.voximplant.android.sdk.calls.VICalls
import com.voximplant.webrtc.EglBase

internal class CallsHostApiImpl : CallsHostApi {

  override fun initialize() {
    if (!VICalls.isInitialized) {
      if (VICalls.eglBase == null) {
        VICalls.eglBase = EglBase.create()
      }
      VICalls.initialize()
    }
  }
}
