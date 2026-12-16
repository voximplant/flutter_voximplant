import '../pigeon/calls_messages.g.dart';
import '../pigeon/core_messages.g.dart';
import 'auth_tokens.dart';
import 'client_state.dart';
import 'connect_options.dart';
import 'connection_error.dart';
import 'disconnect_reason.dart';
import 'login_data.dart';
import 'login_error.dart';
import 'mobile_services.dart';
import 'node.dart';
import 'push_error.dart';
import 'push_expired.dart';

ConnectOptionsDto toConnectOptionsDto(ConnectOptions options) {
  return ConnectOptionsDto(
    node: _toNodeDto(options.node),
    gateways: List<String>.from(options.gateways),
    services: options.services == null
        ? null
        : _toMobileServicesDto(options.services!),
  );
}

ClientState fromClientStateDto(ClientStateDto dto) {
  return switch (dto.kind) {
    ClientStateKindDto.disconnected => Disconnected(
      _fromDisconnectReasonDto(
        dto.disconnectReason ?? DisconnectReasonDto.alreadyDisconnected,
      ),
    ),
    ClientStateKindDto.connecting => const Connecting(),
    ClientStateKindDto.connected => const Connected(),
    ClientStateKindDto.disconnecting => const Disconnecting(),
    ClientStateKindDto.loggingIn => const LoggingIn(),
    ClientStateKindDto.loggedIn => const LoggedIn(),
    ClientStateKindDto.reconnecting => const Reconnecting(),
  };
}

ConnectionError? connectionErrorFromPlatformCode(String code) {
  for (final value in ConnectionError.values) {
    if (value.name == code) {
      return value;
    }
  }
  return null;
}

LoginError? loginErrorFromPlatformCode(String code) {
  for (final value in LoginError.values) {
    if (value.name == code) {
      return value;
    }
  }
  return null;
}

PushError? pushErrorFromPlatformCode(String code) {
  for (final value in PushError.values) {
    if (value.name == code) {
      return value;
    }
  }
  return null;
}

PushExpiredReason fromPushExpiredReasonDto(PushExpiredReasonDto reason) {
  return PushExpiredReason.values.byName(reason.name);
}

LoginData fromLoginDataDto(LoginDataDto dto) {
  return LoginData(
    displayName: dto.displayName,
    tokens: AuthTokens(
      accessToken: dto.accessToken,
      accessTokenLifetime: Duration(seconds: dto.accessTokenLifetimeSeconds),
      refreshToken: dto.refreshToken,
      refreshTokenLifetime: Duration(seconds: dto.refreshTokenLifetimeSeconds),
    ),
  );
}

NodeDto _toNodeDto(Node node) {
  return NodeDto.values.byName(node.name);
}

MobileServicesDto _toMobileServicesDto(MobileServices services) {
  return MobileServicesDto.values.byName(services.name);
}

DisconnectReason _fromDisconnectReasonDto(DisconnectReasonDto reason) {
  return DisconnectReason.values.byName(reason.name);
}
