import 'login_error.dart';

class LoginException implements Exception {
  LoginException(this.code, {this.message});

  final LoginError code;
  final String? message;

  @override
  String toString() {
    final details = message == null ? '' : ': $message';
    return 'LoginException(${code.name})$details';
  }
}
