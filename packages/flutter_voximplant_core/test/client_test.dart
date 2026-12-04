import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_voximplant_core/src/client/client.dart';
import 'package:flutter_voximplant_core/src/client/connect_options.dart';
import 'package:flutter_voximplant_core/src/client/connection_exception.dart';
import 'package:flutter_voximplant_core/src/client/login_exception.dart';
import 'package:flutter_voximplant_core/src/client/node.dart';
import 'package:flutter_voximplant_core/src/pigeon/core_messages.g.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('connect maps invalidState to ConnectionException', () async {
    final client = Client.forTest(
      _FakeClientHostApi()
        ..connectError = PlatformException(code: 'invalidState'),
    );

    expect(
      client.connect(ConnectOptions(node: Node.node1)),
      throwsA(
        isA<ConnectionException>().having(
          (error) => error.code.name,
          'code',
          'invalidState',
        ),
      ),
    );
  });

  test('loginWithPassword maps invalidPassword', () async {
    final client = Client.forTest(
      _FakeClientHostApi()
        ..loginError = PlatformException(
          code: 'invalidPassword',
          message: 'bad',
        ),
    );

    expect(
      client.loginWithPassword(username: 'user', password: 'secret'),
      throwsA(
        isA<LoginException>().having(
          (error) => error.code.name,
          'code',
          'invalidPassword',
        ),
      ),
    );
  });

  test('loginWithAccessToken returns tokens', () async {
    final client = Client.forTest(
      _FakeClientHostApi()
        ..loginData = LoginDataDto(
          displayName: 'Ada',
          accessToken: 'access',
          refreshToken: 'refresh',
          accessTokenLifetimeSeconds: 60,
          refreshTokenLifetimeSeconds: 120,
        ),
    );

    final data = await client.loginWithAccessToken(
      username: 'user',
      accessToken: 'old',
    );

    expect(data.displayName, 'Ada');
    expect(data.tokens.accessToken, 'access');
    expect(data.tokens.accessTokenLifetime.inSeconds, 60);
  });

  test('requestOneTimeKey maps tokenExpired', () async {
    final client = Client.forTest(
      _FakeClientHostApi()
        ..oneTimeKeyError = PlatformException(code: 'tokenExpired'),
    );

    expect(
      client.requestOneTimeKey(username: 'user'),
      throwsA(
        isA<LoginException>().having(
          (error) => error.code.name,
          'code',
          'tokenExpired',
        ),
      ),
    );
  });
}

final class _FakeClientHostApi extends ClientHostApi {
  PlatformException? connectError;
  PlatformException? loginError;
  PlatformException? oneTimeKeyError;
  LoginDataDto? loginData;

  @override
  Future<void> connect(ConnectOptionsDto options) async {
    final error = connectError;
    if (error != null) {
      throw error;
    }
  }

  @override
  Future<LoginDataDto> loginWithPassword(String username, String password) {
    return _login();
  }

  @override
  Future<LoginDataDto> loginWithAccessToken(
    String username,
    String accessToken,
  ) {
    return _login();
  }

  @override
  Future<LoginDataDto> loginWithOneTimeKey(String username, String hash) {
    return _login();
  }

  @override
  Future<String> requestOneTimeKey(String username) async {
    final error = oneTimeKeyError;
    if (error != null) {
      throw error;
    }
    return 'key';
  }

  Future<LoginDataDto> _login() async {
    final error = loginError;
    if (error != null) {
      throw error;
    }
    return loginData!;
  }
}
