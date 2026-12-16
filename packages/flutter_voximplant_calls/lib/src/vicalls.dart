part of '../flutter_voximplant_calls.dart';

abstract final class VICalls {
  VICalls._();

  static final CallsHostApi _host = CallsHostApi();

  static bool _usingPigeon = false;
  static bool _flutterApiRegistered = false;
  static final Map<String, Call> _callsById = {};
  static final StreamController<Map<String, Call>> _callsController =
      StreamController<Map<String, Call>>.broadcast();

  static void _ensurePigeonPlatform() {
    if (_usingPigeon) {
      return;
    }
    FlutterVoximplantCallsPlatform.instance = PigeonCallsPlatform();
    _usingPigeon = true;
  }

  static void _ensureFlutterApi() {
    if (_flutterApiRegistered) {
      return;
    }
    CallsFlutterApi.setUp(_CallsFlutterStateListener());
    _flutterApiRegistered = true;
  }

  static void ensurePlatformRegistered() {
    _ensurePigeonPlatform();
    _ensureFlutterApi();
  }

  /// Active calls.
  static Stream<Map<String, Call>> get calls async* {
    ensurePlatformRegistered();
    yield _snapshotCalls();
    yield* _callsController.stream;
  }

  static Map<String, Call> _snapshotCalls() {
    return Map<String, Call>.unmodifiable(_callsById);
  }

  static void _notifyCallsChanged() {
    if (!_callsController.isClosed) {
      _callsController.add(_snapshotCalls());
    }
  }

  static Call _registerCall(CallDto dto) {
    ensurePlatformRegistered();
    final created = !_callsById.containsKey(dto.id);
    final call = _callsById.putIfAbsent(
      dto.id,
      () => Call._(
        id: dto.id,
        direction: switch (dto.direction) {
          CallDirectionDto.incoming => CallDirection.incoming,
          CallDirectionDto.outgoing => CallDirection.outgoing,
        },
        destination: dto.destination,
      ),
    );
    if (created) {
      _notifyCallsChanged();
    }
    return call;
  }

  static void _removeCall(String callId) {
    if (_callsById.remove(callId) != null) {
      _notifyCallsChanged();
    }
  }

  static Future<T> _invokeHost<T>(
    Future<T> Function(CallsHostApi host) action,
  ) async {
    ensurePlatformRegistered();
    try {
      return await action(_host);
    } on PlatformException catch (error) {
      throw _callExceptionFromPlatform(error);
    }
  }

  static Future<void> _invokeHostVoid(
    Future<void> Function(CallsHostApi host) action,
  ) {
    return _invokeHost(action);
  }

  /// Creates an outgoing call to [destination].
  ///
  /// [destination] is a SIP URI, username, or phone number. Routing is
  /// performed by a VoxEngine scenario. The returned call is created and is
  /// not connected yet.
  ///
  /// When [settings] is null, the platform default call settings are used.
  ///
  /// Throws a [CallException] when the platform rejects creation.
  static Future<Call> createCall({
    required String destination,
    CallSettings? settings,
  }) {
    return _invokeHost(
      (host) => host
          .create(
            destination,
            _toCallSettingsDto(settings ?? const CallSettings()),
          )
          .then(_callFromDto),
    );
  }
}

final class _CallsFlutterStateListener extends CallsFlutterApi {
  @override
  void onCallConnecting(String callId) {
    VICalls._callsById[callId]?._applyState(const CallConnecting());
  }

  @override
  void onCallRinging(String callId, Map<String, String>? headers) {
    VICalls._callsById[callId]?._applyState(
      CallRinging(headers: _headersFromDto(headers)),
    );
  }

  @override
  void onCallRingingEnded(String callId) {
    VICalls._callsById[callId]?._applyState(const CallConnecting());
  }

  @override
  void onCallConnected(
    String callId,
    bool withVideo,
    Map<String, String>? headers,
  ) {
    VICalls._callsById[callId]?._applyState(
      CallConnected(withVideo: withVideo, headers: _headersFromDto(headers)),
    );
  }

  @override
  void onCallReconnecting(String callId) {
    VICalls._callsById[callId]?._applyState(const CallReconnecting());
  }

  @override
  void onCallReconnected(String callId, bool withVideo) {
    VICalls._callsById[callId]?._applyState(
      CallConnected(withVideo: withVideo, headers: null),
    );
  }

  @override
  void onCallDisconnecting(String callId) {
    VICalls._callsById[callId]?._applyState(const CallDisconnecting());
  }

  @override
  void onCallDisconnected(
    String callId,
    CallDisconnectReasonDto reason,
    Map<String, String>? headers,
  ) {
    VICalls._callsById[callId]?._applyState(
      CallDisconnected(
        reason: _disconnectReasonFromDto(reason),
        headers: _headersFromDto(headers),
      ),
    );
    VICalls._removeCall(callId);
  }

  @override
  void onCallFailed(
    String callId,
    int code,
    String message,
    Map<String, String>? headers,
  ) {
    VICalls._callsById[callId]?._applyState(
      CallFailed(
        code: code,
        message: message,
        headers: _headersFromDto(headers),
      ),
    );
    VICalls._removeCall(callId);
  }
}
