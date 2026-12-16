package com.voximplant.flutter_voximplant_android

import com.voximplant.android.sdk.calls.Call
import com.voximplant.android.sdk.calls.CallDirection
import com.voximplant.android.sdk.calls.CallDisconnectReason
import com.voximplant.android.sdk.calls.CallError
import com.voximplant.android.sdk.calls.CallException
import com.voximplant.android.sdk.calls.CallListener
import com.voximplant.android.sdk.calls.CallSettings
import com.voximplant.android.sdk.calls.VICalls
import com.voximplant.webrtc.EglBase
import io.flutter.plugin.common.BinaryMessenger
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch

internal class CallsHostApiImpl(
  binaryMessenger: BinaryMessenger,
) : CallsHostApi {

  private val flutterApi = CallsFlutterApi(binaryMessenger)
  private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
  private val attachedCallIds = mutableSetOf<String>()

  override fun initialize() {
    if (!VICalls.isInitialized) {
      if (VICalls.eglBase == null) {
        VICalls.eglBase = EglBase.create()
      }
      VICalls.initialize()
    }
  }

  override fun create(destination: String, settings: CallSettingsDto): CallDto {
    val trimmedDestination = destination.trim()
    if (trimmedDestination.isEmpty()) {
      throw createCallFlutterError(
        code = "invalidArgument",
        message = "Phone number or SIP URI cannot be empty.",
      )
    }
    val nativeSettings = CallSettings().apply {
      customData = settings.customData
      extraHeaders = settings.extraHeaders
    }
    val call = VICalls.createCall(trimmedDestination, nativeSettings)
      ?: throw createCallFlutterError(
        code = "clientNotLoggedIn",
        message = "Client must be logged in to create a call.",
      )
    attachCall(call)
    return CallDto(
      id = call.id,
      direction = when (call.direction) {
        CallDirection.Incoming -> CallDirectionDto.INCOMING
        CallDirection.Outgoing -> CallDirectionDto.OUTGOING
      },
      destination = call.number,
    )
  }

  override fun start(callId: String) {
    val call: Call =
      VICalls.calls[callId]
        ?: throw createCallFlutterError(
          code = "callNotFound",
          message = "Call not found.",
        )
    attachCall(call)
    try {
      call.start()
    } catch (error: CallException) {
      throw callExceptionToFlutter(error)
    }
    scope.launch { flutterApi.onCallConnecting(call.id) }
  }

  override fun hangup(callId: String, headers: Map<String, String>?) {
    val call: Call = VICalls.calls[callId] ?: throw createCallFlutterError(
        code = "callNotFound",
        message = "Call not found.",
      )
    call.hangup(headers)
  }

  private fun attachCall(call: Call) {
    if (!attachedCallIds.add(call.id)) {
      return
    }
    call.setCallListener(
      object : CallListener {
        override fun onStartRinging(call: Call, headers: Map<String, String>?) {
          scope.launch { flutterApi.onCallRinging(call.id, headers) }
        }

        override fun onStopRinging(call: Call) {
          scope.launch { flutterApi.onCallRingingEnded(call.id) }
        }

        override fun onCallConnected(
          call: Call,
          withVideo: Boolean,
          headers: Map<String, String>?,
        ) {
          scope.launch {
            flutterApi.onCallConnected(call.id, withVideo, headers)
          }
        }

        override fun onCallReconnecting(call: Call) {
          scope.launch { flutterApi.onCallReconnecting(call.id) }
        }

        override fun onCallReconnected(call: Call) {
          scope.launch {
            flutterApi.onCallReconnected(call.id, call.isVideoEnabled)
          }
        }

        override fun onCallDisconnected(
          call: Call,
          headers: Map<String, String>?,
          reason: CallDisconnectReason,
        ) {
          scope.launch {
            flutterApi.onCallDisconnecting(call.id)
            flutterApi.onCallDisconnected(call.id, mapDisconnectReason(reason), headers)
          }
        }

        override fun onCallFailed(
          call: Call,
          code: Int,
          description: String?,
          headers: Map<String, String>?,
        ) {
          scope.launch {
            flutterApi.onCallFailed(
              call.id,
              code.toLong(),
              description.orEmpty(),
              headers,
            )
          }
        }
      },
    )
  }

  private fun mapDisconnectReason(reason: CallDisconnectReason): CallDisconnectReasonDto {
    return when (reason) {
      CallDisconnectReason.AnsweredElsewhere ->
        CallDisconnectReasonDto.ANSWERED_ELSEWHERE
      CallDisconnectReason.LocalEnded -> CallDisconnectReasonDto.LOCAL_ENDED
      CallDisconnectReason.RemoteEnded -> CallDisconnectReasonDto.REMOTE_ENDED
      CallDisconnectReason.ConnectionLost ->
        CallDisconnectReasonDto.CONNECTION_LOST
    }
  }

  private fun callExceptionToFlutter(error: CallException): FlutterError {
    return FlutterError(
      error.error.toPlatformCode(),
      error.description,
      null,
    )
  }

  private fun CallError.toPlatformCode(): String {
    return name.replaceFirstChar(Char::lowercase)
  }

  private fun createCallFlutterError(code: String, message: String): FlutterError {
    return FlutterError(code, message, null)
  }
}
