package com.voximplant.flutter_voximplant_android

import com.voximplant.android.sdk.logging.LogLevel
import com.voximplant.android.sdk.logging.Logger
import java.util.Date
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.launch

/** Forwards SDK [Logger] callbacks to Dart; does not write logs in the plugin. */
internal class FlutterSdkLogger(
  private val flutterApi: CoreLoggingFlutterApi,
  private val scope: CoroutineScope,
) : Logger {
  override fun log(
    level: LogLevel,
    threadId: Int,
    time: Date,
    message: String,
    throwable: Throwable?,
  ) {
    val record =
      LogRecordDto(
        level = level.toDto(),
        message = message,
        timestamp = time.time,
        stackTrace = throwable?.stackTraceToString(),
      )
    scope.launch {
      runCatching { flutterApi.onLogRecord(record) }
    }
  }
}
