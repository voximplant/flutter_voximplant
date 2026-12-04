package com.voximplant.flutter_voximplant_android

import com.voximplant.android.sdk.logging.LogLevel

internal fun LogLevelDto.toAndroid(): LogLevel {
  return when (this) {
    LogLevelDto.OFF -> LogLevel.Verbose
    LogLevelDto.ERROR -> LogLevel.Error
    LogLevelDto.WARNING -> LogLevel.Warning
    LogLevelDto.INFO -> LogLevel.Info
    LogLevelDto.DEBUG -> LogLevel.Debug
    LogLevelDto.VERBOSE -> LogLevel.Verbose
  }
}

internal fun LogLevel.toDto(): LogLevelDto {
  return when (this) {
    LogLevel.Error -> LogLevelDto.ERROR
    LogLevel.Warning -> LogLevelDto.WARNING
    LogLevel.Info -> LogLevelDto.INFO
    LogLevel.Debug -> LogLevelDto.DEBUG
    LogLevel.Verbose -> LogLevelDto.VERBOSE
  }
}
