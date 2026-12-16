part of '../../flutter_voximplant_calls.dart';

/// Audio or video call.
///
/// Obtain an instance from [VICalls.createCall].
final class Call {
  Call._({required this.id, required this.direction, required this.destination})
    : _currentState = const CallCreated();

  /// Call identifier.
  final String id;

  /// Whether the call is incoming or outgoing.
  final CallDirection direction;

  /// SIP URI, username, or phone number of the call.
  final String destination;

  final StreamController<CallState> _stateController =
      StreamController<CallState>.broadcast();

  CallState _currentState;

  /// Call phase updates from the native SDK.
  Stream<CallState> get state async* {
    VICalls.ensurePlatformRegistered();
    yield _currentState;
    yield* _stateController.stream;
  }

  /// Starts an outgoing call.
  ///
  /// Throws [CallException] if the platform rejects the operation. Failures
  /// during connection are reported through call state updates.
  Future<void> start() {
    return VICalls._invokeHostVoid((host) => host.start(id));
  }

  /// Ends the call.
  ///
  /// Optional SIP [headers] are sent with the hangup on the platform.
  ///
  /// Throws [CallException] with [CallError.callNotFound] when the call is
  /// no exists.
  Future<void> hangup({Map<String, String>? headers}) =>
      VICalls._invokeHostVoid((host) => host.hangup(id, headers));

  void _applyState(CallState state) {
    _currentState = state;
    if (!_stateController.isClosed) {
      _stateController.add(state);
    }
  }
}

Call _callFromDto(CallDto dto) {
  return VICalls._registerCall(dto);
}
