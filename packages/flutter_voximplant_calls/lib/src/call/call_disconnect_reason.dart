part of '../../flutter_voximplant_calls.dart';

/// Reason the call ended in [CallDisconnected].
enum CallDisconnectReason {
  /// Another device answered the call.
  answeredElsewhere,

  /// Connection to the Voximplant Cloud has been lost and cannot be recovered during a call.
  connectionLost,

  /// The call was ended locally.
  localEnded,

  /// The call was ended remotely.
  remoteEnded,
}
