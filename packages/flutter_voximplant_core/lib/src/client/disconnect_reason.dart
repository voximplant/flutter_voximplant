enum DisconnectReason {
  alreadyDisconnected,
  connectionLost,
  userInitiated,

  /// iOS only.
  appMovedToBackground,
}
