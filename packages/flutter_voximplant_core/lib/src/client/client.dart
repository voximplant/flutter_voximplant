import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../pigeon/calls_messages.g.dart';
import '../pigeon/core_messages.g.dart';
import '../vicore.dart';
import 'client_pigeon_mapping.dart';
import 'client_state.dart';
import 'connect_options.dart';
import 'connection_error.dart';
import 'connection_exception.dart';
import 'disconnect_reason.dart';
import 'auth_tokens.dart';
import 'login_data.dart';
import 'login_error.dart';
import 'login_exception.dart';
import 'push_error.dart';
import 'push_exception.dart';
import 'push_expired.dart';

/// Voximplant Cloud session: connect, login, disconnect.
final class Client {
  Client._({ClientHostApi? host}) : _host = host ?? ClientHostApi() {
    final listener = _ClientPigeonListener(this);
    ClientFlutterApi.setUp(listener);
    CallsFlutterApi.setUp(listener);
  }

  static final Client instance = Client._();

  @visibleForTesting
  Client.forTest(ClientHostApi host) : this._(host: host);

  final ClientHostApi _host;

  final StreamController<ClientState> _stateController =
      StreamController<ClientState>.broadcast();

  final StreamController<PushExpired> _pushExpiredController =
      StreamController<PushExpired>.broadcast();

  ClientState _currentState = const Disconnected(
    DisconnectReason.alreadyDisconnected,
  );

  bool _stateBootstrapScheduled = false;

  /// Push expiration events.
  Stream<PushExpired> get pushExpired => _pushExpiredController.stream;

  /// Session state updates from the native SDK.
  Stream<ClientState> get state async* {
    _scheduleStateBootstrap();
    yield _currentState;
    yield* _stateController.stream;
  }

  /// Connects to the Voximplant Cloud.
  Future<void> connect(ConnectOptions options) async {
    VICore.ensurePlatformRegistered();
    _scheduleStateBootstrap();
    try {
      await _host.connect(toConnectOptionsDto(options));
    } on PlatformException catch (error) {
      final code = connectionErrorFromPlatformCode(error.code);
      if (code != null) {
        throw ConnectionException(code, message: error.message);
      }
      throw ConnectionException(
        ConnectionError.internalError,
        message: error.message,
      );
    }
  }

  /// Logs in with a password.
  ///
  /// [username] is the full user name, for example
  /// `user@app.account.voximplant.com`.
  Future<LoginData> loginWithPassword({
    required String username,
    required String password,
  }) {
    return _login(() => _host.loginWithPassword(username, password));
  }

  /// Logs in with an access token from a previous login.
  Future<LoginData> loginWithAccessToken({
    required String username,
    required String accessToken,
  }) async {
    return _login(() => _host.loginWithAccessToken(username, accessToken));
  }

  /// Requests a one-time key for [username].
  ///
  /// The key is used to build the hash for [loginWithOneTimeKey].
  Future<String> requestOneTimeKey({required String username}) {
    return _loginCall(() => _host.requestOneTimeKey(username));
  }

  /// Logs in with a one-time key hash.
  ///
  /// [hash] is `MD5(oneTimeKey + "|" + MD5(user + ":voximplant.com:" + password))`,
  /// where `user` is the name before `@`.
  Future<LoginData> loginWithOneTimeKey({
    required String username,
    required String hash,
  }) async {
    return _login(() => _host.loginWithOneTimeKey(username, hash));
  }

  /// Refreshes the access and refresh tokens.
  Future<AuthTokens> refreshTokens({
    required String username,
    required String refreshToken,
  }) async {
    final data = await _login(
      () => _host.refreshTokens(username, refreshToken),
    );
    return data.tokens;
  }

  /// Registers a push token with the Voximplant Cloud.
  ///
  /// On Android, [pushToken] is an FCM or HMS registration token. On iOS, it
  /// is the hexadecimal VoIP token from PushKit. Set [bundleId] when several
  /// apps or push certificates share one Voximplant application.
  ///
  /// Throws a [PushException] when registration fails. Push notifications are
  /// unavailable on macOS.
  Future<void> registerPushToken({
    required String pushToken,
    String? bundleId,
  }) {
    return _pushCall(() => _host.registerPushToken(pushToken, bundleId));
  }

  /// Unregisters a push token so the cloud stops notifying this device.
  ///
  /// [pushToken] and [bundleId] are the same values passed to
  /// [registerPushToken].
  ///
  /// Throws a [PushException] when unregistration fails.
  Future<void> unregisterPushToken({
    required String pushToken,
    String? bundleId,
  }) {
    return _pushCall(() => _host.unregisterPushToken(pushToken, bundleId));
  }

  /// Passes an incoming push [payload] to the native SDK.
  ///
  /// Returns the request id that a later [PushExpired] event carries, or
  /// `null` when [payload] is not a Voximplant push.
  ///
  /// Throws a [PushException] when the payload cannot be processed.
  Future<String?> handlePushNotification({
    required Map<String, dynamic> payload,
  }) {
    return _pushCall(() => _host.handlePushNotification(jsonEncode(payload)));
  }

  Future<T> _pushCall<T>(Future<T> Function() call) async {
    VICore.ensurePlatformRegistered();
    try {
      return await call();
    } on PlatformException catch (error) {
      throw _pushException(error);
    }
  }

  PushException _pushException(PlatformException error) {
    final code = pushErrorFromPlatformCode(error.code);
    if (code != null) {
      return PushException(code, message: error.message);
    }
    return PushException(
      PushError.internalError,
      message:
          '${error.code}${error.message == null ? '' : ': ${error.message}'}',
    );
  }

  Future<LoginData> _login(Future<LoginDataDto> Function() call) async {
    return fromLoginDataDto(await _loginCall(call));
  }

  Future<T> _loginCall<T>(Future<T> Function() call) async {
    VICore.ensurePlatformRegistered();
    _scheduleStateBootstrap();
    try {
      return await call();
    } on PlatformException catch (error) {
      throw _loginException(error);
    }
  }

  LoginException _loginException(PlatformException error) {
    final code = loginErrorFromPlatformCode(error.code);
    if (code != null) {
      return LoginException(code, message: error.message);
    }
    return LoginException(
      LoginError.internalError,
      message:
          '${error.code}${error.message == null ? '' : ': ${error.message}'}',
    );
  }

  /// Closes the connection with the Voximplant Cloud.
  Future<void> disconnect() async {
    VICore.ensurePlatformRegistered();
    _scheduleStateBootstrap();
    await _host.disconnect();
  }

  void _scheduleStateBootstrap() {
    if (_stateBootstrapScheduled) {
      return;
    }
    _stateBootstrapScheduled = true;
    unawaited(_bootstrapState());
  }

  Future<void> _bootstrapState() async {
    try {
      final dto = await _host.readClientState();
      _applyState(fromClientStateDto(dto));
    } on Object {
      // Native client is not ready yet; keep default disconnected state.
    }
  }

  void _applyState(ClientState state) {
    _currentState = state;
    if (!_stateController.isClosed) {
      _stateController.add(state);
    }
  }

  void _emitPushExpired(PushExpired event) {
    if (!_pushExpiredController.isClosed) {
      _pushExpiredController.add(event);
    }
  }
}

final class _ClientPigeonListener implements ClientFlutterApi, CallsFlutterApi {
  _ClientPigeonListener(this._client);

  final Client _client;

  @override
  void onClientStateChanged(ClientStateDto state) {
    _client._applyState(fromClientStateDto(state));
  }

  @override
  void onPushExpired(String uuid, PushExpiredReasonDto reason) {
    _client._emitPushExpired(
      PushExpired(uuid: uuid, reason: fromPushExpiredReasonDto(reason)),
    );
  }
}
