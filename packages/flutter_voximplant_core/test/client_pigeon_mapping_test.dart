import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_voximplant_core/src/client/client_pigeon_mapping.dart';
import 'package:flutter_voximplant_core/src/pigeon/core_messages.g.dart';
import 'package:flutter_voximplant_core/src/client/client_state.dart';
import 'package:flutter_voximplant_core/src/client/connect_options.dart';
import 'package:flutter_voximplant_core/src/client/disconnect_reason.dart';
import 'package:flutter_voximplant_core/src/client/node.dart';

void main() {
  test('maps connect options to pigeon DTO', () {
    final dto = toConnectOptionsDto(
      ConnectOptions(node: Node.node3, gateways: const ['gw1']),
    );
    expect(dto.node, NodeDto.node3);
    expect(dto.gateways, ['gw1']);
    expect(dto.services, isNull);
  });

  test('maps login data DTO to durations', () {
    final data = fromLoginDataDto(
      LoginDataDto(
        displayName: 'Ada',
        accessToken: 'access',
        refreshToken: 'refresh',
        accessTokenLifetimeSeconds: 30,
        refreshTokenLifetimeSeconds: 3600,
      ),
    );
    expect(data.displayName, 'Ada');
    expect(data.tokens.accessTokenLifetime, const Duration(seconds: 30));
    expect(data.tokens.refreshTokenLifetime, const Duration(seconds: 3600));
  });

  test('maps disconnected client state DTO', () {
    final state = fromClientStateDto(
      ClientStateDto(
        kind: ClientStateKindDto.disconnected,
        disconnectReason: DisconnectReasonDto.connectionLost,
      ),
    );
    expect(state, isA<Disconnected>());
    expect((state as Disconnected).reason, DisconnectReason.connectionLost);
  });
}
