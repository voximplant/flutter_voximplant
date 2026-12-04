import 'disconnect_reason.dart';

/// Current session state of [Client].
sealed class ClientState {
  const ClientState();
}

final class Disconnected extends ClientState {
  const Disconnected(this.reason);

  final DisconnectReason reason;
}

final class Connecting extends ClientState {
  const Connecting();
}

final class Connected extends ClientState {
  const Connected();
}

final class Disconnecting extends ClientState {
  const Disconnecting();
}

final class LoggingIn extends ClientState {
  const LoggingIn();
}

final class LoggedIn extends ClientState {
  const LoggedIn();
}

final class Reconnecting extends ClientState {
  const Reconnecting();
}
