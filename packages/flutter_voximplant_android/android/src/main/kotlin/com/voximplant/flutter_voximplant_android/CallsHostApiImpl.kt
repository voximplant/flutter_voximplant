package com.voximplant.flutter_voximplant_android

import com.voximplant.android.sdk.calls.PushExpiredListener
import com.voximplant.android.sdk.calls.PushExpiredReason
import com.voximplant.android.sdk.calls.VICalls
import com.voximplant.webrtc.EglBase
import io.flutter.plugin.common.BinaryMessenger
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch

internal class CallsHostApiImpl(
  binaryMessenger: BinaryMessenger,
) : CallsHostApi, PushExpiredListener {

  private val flutterApi = CallsFlutterApi(binaryMessenger)
  private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)

  override fun initialize() {
    if (!VICalls.isInitialized) {
      if (VICalls.eglBase == null) {
        VICalls.eglBase = EglBase.create()
      }
      VICalls.initialize()
    }
    VICalls.pushExpiredListener = this
  }

  fun dispose() {
    if (VICalls.pushExpiredListener === this) {
      VICalls.pushExpiredListener = null
    }
  }

  override fun onPushExpired(requestUuid: String, reason: PushExpiredReason) {
    val dto = mapPushExpiredReason(reason)
    scope.launch {
      flutterApi.onPushExpired(requestUuid, dto)
    }
  }

  private fun mapPushExpiredReason(reason: PushExpiredReason): PushExpiredReasonDto =
    when (reason) {
      PushExpiredReason.Unknown -> PushExpiredReasonDto.UNKNOWN
      PushExpiredReason.SessionTerminated -> PushExpiredReasonDto.SESSION_TERMINATED
      PushExpiredReason.CallNotFound -> PushExpiredReasonDto.CALL_NOT_FOUND
      PushExpiredReason.AnsweredElsewhere -> PushExpiredReasonDto.ANSWERED_ELSEWHERE
      PushExpiredReason.CallAlreadyEnded -> PushExpiredReasonDto.CALL_ALREADY_ENDED
      PushExpiredReason.CallNotCreated -> PushExpiredReasonDto.CALL_NOT_CREATED
      PushExpiredReason.FeedbackPayloadInvalid -> PushExpiredReasonDto.FEEDBACK_PAYLOAD_INVALID
    }
}