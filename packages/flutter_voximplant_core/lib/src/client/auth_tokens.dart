/// Access and refresh tokens returned by a successful login.
class AuthTokens {
  AuthTokens({
    required this.accessToken,
    required this.accessTokenLifetime,
    required this.refreshToken,
    required this.refreshTokenLifetime,
  });

  final String accessToken;
  final Duration accessTokenLifetime;
  final String refreshToken;
  final Duration refreshTokenLifetime;
}
