part of '../../flutter_voximplant_calls.dart';

/// Current phase of a call.
sealed class CallState {
  const CallState();
}

/// Call object exists and signaling has not started.
final class CallCreated extends CallState {
  const CallCreated();
}

/// Call setup is in progress.
final class CallConnecting extends CallState {
  const CallConnecting();
}

/// Remote endpoint is ringing.
final class CallRinging extends CallState {
  const CallRinging({this.headers});

  final Map<String, String>? headers;
}

/// Call media is active.
final class CallConnected extends CallState {
  const CallConnected({required this.withVideo, this.headers});

  final bool withVideo;
  final Map<String, String>? headers;
}

/// Call is reconnecting after a network interruption.
final class CallReconnecting extends CallState {
  const CallReconnecting();
}

/// Call teardown is in progress.
final class CallDisconnecting extends CallState {
  const CallDisconnecting();
}

/// Call has ended.
final class CallDisconnected extends CallState {
  const CallDisconnected({required this.reason, this.headers});

  final CallDisconnectReason reason;
  final Map<String, String>? headers;
}

/// Call failed to connect or was rejected during setup.
final class CallFailed extends CallState {
  const CallFailed({required this.code, this.message, this.headers});

  final int code;
  final String? message;
  final Map<String, String>? headers;
}
