/// Failure of a push token registration or unregistration.
enum PushError {
  /// The request was dropped because too many operations were still pending.
  cancelled,

  /// The cloud connection closed while the request was in progress.
  connectionClosed,

  /// The native SDK reported an internal failure.
  internalError,

  /// The token cannot be registered, for example because it is empty.
  invalidToken,

  /// The cloud did not answer before the deadline.
  timeout,
}
