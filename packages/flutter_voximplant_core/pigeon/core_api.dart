import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/pigeon/core_messages.g.dart',
    dartPackageName: 'flutter_voximplant_core',
    kotlinOut:
        '../flutter_voximplant_android/android/src/main/kotlin/com/voximplant/flutter_voximplant_android/CoreMessages.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'com.voximplant.flutter_voximplant_android',
    ),
    swiftOut:
        '../flutter_voximplant_darwin/darwin/flutter_voximplant_darwin/Sources/flutter_voximplant_darwin/CoreMessages.g.swift',
  ),
)
@HostApi()
abstract class CoreHostApi {
  void initialize();
}

enum NodeDto {
  node1,
  node2,
  node3,
  node4,
  node5,
  node6,
  node7,
  node8,
  node9,
  node10,
  node11,
  node12,
  node13,
}

enum MobileServicesDto { google, huawei }

class ConnectOptionsDto {
  ConnectOptionsDto({
    required this.node,
    required this.gateways,
    this.services,
  });

  final NodeDto node;
  final List<String> gateways;
  final MobileServicesDto? services;
}

enum ConnectionErrorDto {
  internalError,
  interrupted,
  invalidState,
  networkIssues,
  timeout,
}

enum DisconnectReasonDto {
  alreadyDisconnected,
  connectionLost,
  userInitiated,
  appMovedToBackground,
}

enum ClientStateKindDto {
  disconnected,
  connecting,
  connected,
  disconnecting,
  loggingIn,
  loggedIn,
  reconnecting,
}

class ClientStateDto {
  ClientStateDto({required this.kind, this.disconnectReason});

  final ClientStateKindDto kind;
  final DisconnectReasonDto? disconnectReason;
}

class LoginDataDto {
  LoginDataDto({
    this.displayName,
    required this.accessToken,
    required this.refreshToken,
    required this.accessTokenLifetimeSeconds,
    required this.refreshTokenLifetimeSeconds,
  });

  final String? displayName;
  final String accessToken;
  final String refreshToken;
  final int accessTokenLifetimeSeconds;
  final int refreshTokenLifetimeSeconds;
}

@HostApi()
abstract class ClientHostApi {
  ClientStateDto readClientState();

  @async
  void connect(ConnectOptionsDto options);

  void disconnect();

  @async
  LoginDataDto loginWithPassword(String username, String password);

  @async
  LoginDataDto loginWithAccessToken(String username, String accessToken);

  @async
  String requestOneTimeKey(String username);

  @async
  LoginDataDto loginWithOneTimeKey(String username, String hash);

  @async
  LoginDataDto refreshTokens(String username, String refreshToken);

  @async
  void registerPushToken(String pushToken, String? bundleId);

  @async
  void unregisterPushToken(String pushToken, String? bundleId);

  @async
  String? handlePushNotification(String payloadJson);
}

@FlutterApi()
abstract class ClientFlutterApi {
  void onClientStateChanged(ClientStateDto state);
}
