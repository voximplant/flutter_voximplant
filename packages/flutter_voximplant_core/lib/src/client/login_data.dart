import 'auth_tokens.dart';

class LoginData {
  LoginData({required this.displayName, required this.tokens});

  final String? displayName;
  final AuthTokens tokens;
}
