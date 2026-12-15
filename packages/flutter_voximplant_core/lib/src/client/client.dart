import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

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

/// Voximplant Cloud session: connect, login, disconnect.
final class Client {
  Client._({ClientHostApi? host}) : _host = host ?? ClientHostApi() {
    ClientFlutterApi.setUp(_ClientFlutterStateListener(this));
  }

  static final Client instance = Client._();

  @visibleForTesting
  Client.forTest(ClientHostApi host) : this._(host: host);

  final ClientHostApi _host;

  final StreamController<ClientState> _stateController =
      StreamController<ClientState>.broadcast();

  ClientState _currentState = const Disconnected(
    DisconnectReason.alreadyDisconnected,
  );

  bool _stateBootstrapScheduled = false;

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
}

final class _ClientFlutterStateListener extends ClientFlutterApi {
  _ClientFlutterStateListener(this._client);

  final Client _client;

  @override
  void onClientStateChanged(ClientStateDto state) {
    _client._applyState(fromClientStateDto(state));
  }
}
