package com.voximplant.flutter_voximplant_android

import android.content.Context
import com.voximplant.android.sdk.core.VICore
import com.voximplant.android.sdk.logging.FileLogger
import com.voximplant.android.sdk.logging.LogLevel
import io.flutter.plugin.common.BinaryMessenger
import java.io.File
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel

internal class LoggingHostApiImpl(
  private val context: Context,
  binaryMessenger: BinaryMessenger,
) : LoggingHostApi {
  private val flutterApi = CoreLoggingFlutterApi(binaryMessenger)
  private val logForwardScope =
    CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
  private var bridgeLogger: FlutterSdkLogger? = null
  private var fileLogger: FileLogger? = null

  fun initialize() {
    check(VICore.isInitialized) { "VICore.initialize must run before logging" }
    VICore.logging.level = LogLevel.Info
    VICore.logging.enableLogcat = true
    attachBridgeLogger()
  }

  fun dispose() {
    if (!VICore.isInitialized) {
      return
    }
    val loggers = VICore.logging.loggers
    fileLogger?.let { loggers.remove(it) }
    fileLogger = null
    bridgeLogger?.let { loggers.remove(it) }
    bridgeLogger = null
    logForwardScope.cancel()
  }

  private fun attachBridgeLogger() {
    if (bridgeLogger != null) {
      return
    }
    val logger = FlutterSdkLogger(flutterApi, logForwardScope)
    bridgeLogger = logger
    val list = VICore.logging.loggers
    if (!list.contains(logger)) {
      list.add(logger)
    }
  }

  private fun requireCore() {
    check(VICore.isInitialized) { "VICore is not initialized" }
  }

  override fun configureLogger(level: LogLevelDto) {
    requireCore()
    if (level == LogLevelDto.OFF) {
      VICore.logging.enableLogcat = false
      detachBridgeLogger()
      return
    }
    VICore.logging.enableLogcat = true
    VICore.logging.level = level.toAndroid()
    attachBridgeLogger()
  }

  private fun detachBridgeLogger() {
    val logger = bridgeLogger ?: return
    if (VICore.isInitialized) {
      VICore.logging.loggers.remove(logger)
    }
    bridgeLogger = null
  }

  override fun configureFileLogger(configuration: FileLoggerConfigurationDto) {
    requireCore()
    val loggers = VICore.logging.loggers

    if (configuration.level == LogLevelDto.OFF) {
      fileLogger?.let { loggers.remove(it) }
      fileLogger = null
      return
    }

    if (configuration.fileSizeLimitBytes <= 0) {
      throw FlutterError("invalidArguments", "fileSizeLimitBytes must be positive", null)
    }

    val level = configuration.level.toAndroid()
    val fileName = configuration.fileName ?: "voximplant.log"

    try {
      val logger =
        configuration.directoryPath?.let { path ->
          val dir = File(path)
          if (!dir.isDirectory) {
            throw FlutterError("invalidArguments", "directoryPath is not a directory", null)
          }
          FileLogger(
            dir,
            fileName,
            configuration.fileSizeLimitBytes.toLong(),
            level,
          )
        }
          ?: FileLogger(
            context,
            fileName,
            configuration.fileSizeLimitBytes.toLong(),
            level,
          )

      loggers.add(logger)
      fileLogger?.let { previous ->
        if (previous !== logger) {
          loggers.remove(previous)
        }
      }
      fileLogger = logger
    } catch (error: FlutterError) {
      throw error
    } catch (error: SecurityException) {
      throw FlutterError("systemSecurity", error.message, null)
    } catch (error: Exception) {
      throw FlutterError("fileOpenFailed", error.message, null)
    }
  }
}
