import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_voximplant/flutter_voximplant.dart';

/// Saved sign-in fields. The password is never stored.
///
/// On Android the values are encrypted with AES-GCM; the key is in the
/// Android Keystore. On Apple they live in the Keychain.
class LoginCredentials {
  const LoginCredentials({
    required this.username,
    required this.node,
    this.accessToken,
    this.accessTokenExpiresAt,
    this.refreshToken,
    this.refreshTokenExpiresAt,
    this.displayName,
  });

  final String username;
  final Node node;
  final String? accessToken;
  final DateTime? accessTokenExpiresAt;
  final String? refreshToken;
  final DateTime? refreshTokenExpiresAt;
  final String? displayName;

  bool get hasValidAccessToken => _isValid(accessToken, accessTokenExpiresAt);

  bool get hasValidRefreshToken =>
      _isValid(refreshToken, refreshTokenExpiresAt);

  static const _storage = FlutterSecureStorage(aOptions: AndroidOptions());

  static const _usernameKey = 'login_username';
  static const _nodeKey = 'login_node';
  static const _accessTokenKey = 'login_access_token';
  static const _accessTokenExpiresAtKey = 'login_access_token_expires_at';
  static const _refreshTokenKey = 'login_refresh_token';
  static const _refreshTokenExpiresAtKey = 'login_refresh_token_expires_at';
  static const _displayNameKey = 'login_display_name';

  static Future<LoginCredentials?> load() async {
    final username = await _storage.read(key: _usernameKey);
    if (username == null || username.isEmpty) {
      return null;
    }
    final nodeName = await _storage.read(key: _nodeKey);
    final node = Node.values
        .where((value) => value.name == nodeName)
        .firstOrNull;
    return LoginCredentials(
      username: username,
      node: node ?? Node.node1,
      accessToken: await _storage.read(key: _accessTokenKey),
      accessTokenExpiresAt: await _readExpiry(_accessTokenExpiresAtKey),
      refreshToken: await _storage.read(key: _refreshTokenKey),
      refreshTokenExpiresAt: await _readExpiry(_refreshTokenExpiresAtKey),
      displayName: await _storage.read(key: _displayNameKey),
    );
  }

  static Future<void> save({
    required String username,
    required Node node,
    required String accessToken,
    required Duration accessTokenLifetime,
    required String refreshToken,
    required Duration refreshTokenLifetime,
    String? displayName,
  }) async {
    await _storage.write(key: _usernameKey, value: username);
    await _storage.write(key: _nodeKey, value: node.name);
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(
      key: _accessTokenExpiresAtKey,
      value: DateTime.now()
          .add(accessTokenLifetime)
          .millisecondsSinceEpoch
          .toString(),
    );
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
    await _storage.write(
      key: _refreshTokenExpiresAtKey,
      value: DateTime.now()
          .add(refreshTokenLifetime)
          .millisecondsSinceEpoch
          .toString(),
    );
    if (displayName == null || displayName.isEmpty) {
      await _storage.delete(key: _displayNameKey);
    } else {
      await _storage.write(key: _displayNameKey, value: displayName);
    }
  }

  /// Drops both tokens. Username and node stay for the login form.
  static Future<void> clearTokens() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _accessTokenExpiresAtKey);
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _refreshTokenExpiresAtKey);
    await _storage.delete(key: _displayNameKey);
  }

  static bool _isValid(String? token, DateTime? expiresAt) {
    if (token == null || token.isEmpty || expiresAt == null) {
      return false;
    }
    return DateTime.now().isBefore(expiresAt);
  }

  static Future<DateTime?> _readExpiry(String key) async {
    final raw = await _storage.read(key: key);
    final millis = int.tryParse(raw ?? '');
    if (millis == null) {
      return null;
    }
    return DateTime.fromMillisecondsSinceEpoch(millis);
  }
}
