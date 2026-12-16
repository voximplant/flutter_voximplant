package com.voximplant.flutter_voximplant_android

import com.voximplant.android.sdk.core.AuthParams
import com.voximplant.android.sdk.core.Client
import com.voximplant.android.sdk.core.GenerateOneTimeKeyCallback
import com.voximplant.android.sdk.core.ClientSessionListener
import com.voximplant.android.sdk.core.ClientState
import com.voximplant.android.sdk.core.ConnectOptions
import com.voximplant.android.sdk.core.ConnectionCallback
import com.voximplant.android.sdk.core.ConnectionError
import com.voximplant.android.sdk.core.DisconnectReason
import com.voximplant.android.sdk.core.LoginCallback
import com.voximplant.android.sdk.core.LoginError
import com.voximplant.android.sdk.core.PushConfig
import com.voximplant.android.sdk.core.PushTokenError
import com.voximplant.android.sdk.core.RefreshTokenCallback
import com.voximplant.android.sdk.core.RegisterPushTokenCallback
import com.voximplant.android.sdk.core.MobileServices
import com.voximplant.android.sdk.core.Node
import io.flutter.plugin.common.BinaryMessenger
import org.json.JSONException
import org.json.JSONObject
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlin.coroutines.resume
import kotlin.coroutines.resumeWithException

internal class ClientHostApiImpl(
  binaryMessenger: BinaryMessenger,
) : ClientHostApi, ClientSessionListener {

  private val flutterApi = ClientFlutterApi(binaryMessenger)
  private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)

  private var lastDisconnectReason = DisconnectReasonDto.ALREADY_DISCONNECTED

  init {
    Client.setClientSessionListener(this)
    emitCurrentState()
  }

  fun dispose() {
    Client.setClientSessionListener(null)
  }

  override fun readClientState(): ClientStateDto = mapClientState(
    Client.clientState,
    lastDisconnectReason,
  )

  override suspend fun connect(options: ConnectOptionsDto) {
    val connectOptions = ConnectOptions(mapNode(options.node)).apply {
      gateways = options.gateways.toMutableList()
      options.services?.let { services = mapMobileServices(it) }
    }
    emitCurrentState()
    suspendCancellableCoroutine { continuation ->
      Client.connect(
        connectOptions,
        object : ConnectionCallback {
          override fun onSuccess() {
            emitCurrentState()
            continuation.resume(Unit)
          }

          override fun onFailure(error: ConnectionError) {
            emitCurrentState()
            continuation.resumeWithException(
              FlutterError(
                mapConnectionErrorCode(error),
                null,
                null,
              ),
            )
          }
        },
      )
    }
  }

  override fun disconnect() {
    Client.disconnect()
    emitCurrentState()
  }

  override suspend fun loginWithPassword(username: String, password: String): LoginDataDto =
    suspendCancellableCoroutine { continuation ->
      Client.login(username, password, loginCallback(continuation))
    }

  override suspend fun loginWithAccessToken(
    username: String,
    accessToken: String,
  ): LoginDataDto = suspendCancellableCoroutine { continuation ->
    Client.loginWithAccessToken(username, accessToken, loginCallback(continuation))
  }

  override suspend fun requestOneTimeKey(username: String): String =
    suspendCancellableCoroutine { continuation ->
      Client.requestOneTimeKey(
        username,
        object : GenerateOneTimeKeyCallback {
          override fun onSuccess(oneTimeKey: String) {
            continuation.resume(oneTimeKey)
          }

          override fun onFailure(error: LoginError) {
            continuation.resumeWithException(loginFailure(error))
          }
        },
      )
    }

  override suspend fun loginWithOneTimeKey(username: String, hash: String): LoginDataDto =
    suspendCancellableCoroutine { continuation ->
      Client.loginWithOneTimeKey(username, hash, loginCallback(continuation))
    }

  private fun loginCallback(
    continuation: kotlin.coroutines.Continuation<LoginDataDto>,
  ): LoginCallback = object : LoginCallback {
    override fun onSuccess(displayName: String, authParams: AuthParams?) {
      emitCurrentState()
      if (authParams == null) {
        continuation.resumeWithException(
          FlutterError("internalError", "Login completed without auth tokens", null),
        )
        return
      }
      continuation.resume(loginData(displayName, authParams))
    }

    override fun onFailure(error: LoginError) {
      emitCurrentState()
      continuation.resumeWithException(loginFailure(error))
    }
  }

  override suspend fun registerPushToken(pushToken: String, bundleId: String?) {
    awaitPushToken { callback ->
      Client.registerForPushNotifications(
        PushConfig(pushToken, bundleId),
        callback,
      )
    }
  }

  override suspend fun unregisterPushToken(pushToken: String, bundleId: String?) {
    awaitPushToken { callback ->
      Client.unregisterFromPushNotifications(
        PushConfig(pushToken, bundleId),
        callback,
      )
    }
  }

  override suspend fun handlePushNotification(payloadJson: String): String? {
    return Client.handlePushNotification(payloadMap(payloadJson))
  }

  private suspend fun awaitPushToken(
    call: (RegisterPushTokenCallback) -> Unit,
  ) {
    suspendCancellableCoroutine { continuation ->
      call(
        object : RegisterPushTokenCallback {
          override fun onSuccess() {
            continuation.resume(Unit)
          }

          override fun onFailure(error: PushTokenError) {
            continuation.resumeWithException(pushFailure(error))
          }
        },
      )
    }
  }

  private fun pushFailure(error: PushTokenError) = FlutterError(
    mapPushTokenErrorCode(error),
    error.name,
    null,
  )

  private fun payloadMap(payloadJson: String): Map<String, String> {
    val json = try {
      JSONObject(payloadJson)
    } catch (_: JSONException) {
      throw FlutterError("internalError", "Push payload is not a JSON object", null)
    }
    val payload = mutableMapOf<String, String>()
    val keys = json.keys()
    while (keys.hasNext()) {
      val key = keys.next()
      val value = json.opt(key)
      payload[key] = if (value == null || value == JSONObject.NULL) {
        ""
      } else if (value is String) {
        value
      } else {
        value.toString()
      }
    }
    return payload
  }

  override suspend fun refreshTokens(username: String, refreshToken: String): LoginDataDto =
    suspendCancellableCoroutine { continuation ->
      Client.refreshToken(
        username,
        refreshToken,
        object : RefreshTokenCallback {
          override fun onSuccess(authParams: AuthParams) {
            continuation.resume(loginData(displayName = null, authParams = authParams))
          }

          override fun onFailure(error: LoginError) {
            continuation.resumeWithException(loginFailure(error))
          }
        },
      )
    }

  private fun loginData(displayName: String?, authParams: AuthParams) = LoginDataDto(
    displayName = displayName,
    accessToken = authParams.accessToken,
    refreshToken = authParams.refreshToken,
    accessTokenLifetimeSeconds = authParams.accessTokenTimeExpired.toLong(),
    refreshTokenLifetimeSeconds = authParams.refreshTokenTimeExpired.toLong(),
  )

  private fun loginFailure(error: LoginError) = FlutterError(
    mapLoginErrorCode(error),
    error.name,
    null,
  )

  override fun onConnectionClosed(reason: DisconnectReason) {
    lastDisconnectReason = mapDisconnectReason(reason)
    emitCurrentState()
  }

  override fun onReconnecting() {
    emitCurrentState()
  }

  override fun onReconnected() {
    emitCurrentState()
  }

  private fun emitCurrentState() {
    val dto = mapClientState(Client.clientState, lastDisconnectReason)
    scope.launch {
      flutterApi.onClientStateChanged(dto)
    }
  }

  private fun mapClientState(
    state: ClientState,
    disconnectReason: DisconnectReasonDto,
  ): ClientStateDto =
    when (state) {
      ClientState.Disconnected ->
        ClientStateDto(ClientStateKindDto.DISCONNECTED, disconnectReason)
      ClientState.Connecting ->
        ClientStateDto(ClientStateKindDto.CONNECTING, null)
      ClientState.Connected ->
        ClientStateDto(ClientStateKindDto.CONNECTED, null)
      ClientState.Disconnecting ->
        ClientStateDto(ClientStateKindDto.DISCONNECTING, null)
      ClientState.LoggingIn ->
        ClientStateDto(ClientStateKindDto.LOGGING_IN, null)
      ClientState.LoggedIn ->
        ClientStateDto(ClientStateKindDto.LOGGED_IN, null)
      ClientState.Reconnecting ->
        ClientStateDto(ClientStateKindDto.RECONNECTING, null)
    }

  private fun mapNode(node: NodeDto): Node =
    when (node) {
      NodeDto.NODE1 -> Node.Node1
      NodeDto.NODE2 -> Node.Node2
      NodeDto.NODE3 -> Node.Node3
      NodeDto.NODE4 -> Node.Node4
      NodeDto.NODE5 -> Node.Node5
      NodeDto.NODE6 -> Node.Node6
      NodeDto.NODE7 -> Node.Node7
      NodeDto.NODE8 -> Node.Node8
      NodeDto.NODE9 -> Node.Node9
      NodeDto.NODE10 -> Node.Node10
      NodeDto.NODE11 -> Node.Node11
      NodeDto.NODE12 -> Node.Node12
      NodeDto.NODE13 -> Node.Node13
    }

  private fun mapMobileServices(services: MobileServicesDto): MobileServices =
    when (services) {
      MobileServicesDto.GOOGLE -> MobileServices.Google
      MobileServicesDto.HUAWEI -> MobileServices.Huawei
    }

  private fun mapDisconnectReason(reason: DisconnectReason): DisconnectReasonDto =
    when (reason) {
      DisconnectReason.AlreadyDisconnected -> DisconnectReasonDto.ALREADY_DISCONNECTED
      DisconnectReason.UserInitiated -> DisconnectReasonDto.USER_INITIATED
      DisconnectReason.ConnectionLost -> DisconnectReasonDto.CONNECTION_LOST
    }

  private fun mapLoginErrorCode(error: LoginError): String =
    when (error) {
      LoginError.AccountFrozen -> "accountFrozen"
      LoginError.InternalError -> "internalError"
      LoginError.Interrupted -> "interrupted"
      LoginError.InvalidPassword -> "invalidPassword"
      LoginError.InvalidState -> "invalidState"
      LoginError.InvalidUsername -> "invalidUsername"
      LoginError.MauAccessDenied -> "mauAccessDenied"
      LoginError.NetworkIssues -> "networkIssues"
      LoginError.Timeout -> "timeout"
      LoginError.TokenExpired -> "tokenExpired"
    }

  private fun mapPushTokenErrorCode(error: PushTokenError): String =
    when (error) {
      PushTokenError.Cancelled -> "cancelled"
      PushTokenError.ConnectionClosed -> "connectionClosed"
      PushTokenError.InternalError -> "internalError"
      PushTokenError.InvalidToken -> "invalidToken"
      PushTokenError.Timeout -> "timeout"
    }

  private fun mapConnectionErrorCode(error: ConnectionError): String =
    when (error) {
      ConnectionError.InternalError -> "internalError"
      ConnectionError.Interrupted -> "interrupted"
      ConnectionError.InvalidState -> "invalidState"
      ConnectionError.NetworkIssues -> "networkIssues"
      ConnectionError.Timeout -> "timeout"
    }
}