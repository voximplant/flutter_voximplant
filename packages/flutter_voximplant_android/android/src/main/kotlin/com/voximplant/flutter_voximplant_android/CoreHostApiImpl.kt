package com.voximplant.flutter_voximplant_android

import android.content.Context
import com.voximplant.android.sdk.core.VICore
import io.flutter.plugin.common.BinaryMessenger

internal class CoreHostApiImpl(
  private val applicationContext: Context,
  binaryMessenger: BinaryMessenger,
) : CoreHostApi {

  val logging: LoggingHostApiImpl =
    LoggingHostApiImpl(applicationContext, binaryMessenger)

  override fun initialize() {
    if (!VICore.isInitialized) {
      VICore.subVersion = "flutter-4.0.0-dev"
      VICore.initialize(applicationContext)
    }
    logging.initialize()
  }

  fun dispose() {
    logging.dispose()
  }
}
