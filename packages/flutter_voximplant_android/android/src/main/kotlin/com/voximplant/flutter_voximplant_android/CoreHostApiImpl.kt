package com.voximplant.flutter_voximplant_android

import android.content.Context
import com.voximplant.android.sdk.core.VICore

internal class CoreHostApiImpl(
  private val applicationContext: Context,
) : CoreHostApi {

  override fun initialize() {
    if (!VICore.isInitialized) {
      VICore.subVersion = "flutter-4.0.0-dev"
      VICore.initialize(applicationContext)
    }
  }
}
