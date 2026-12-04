import 'connection_error.dart';

class ConnectionException implements Exception {
  ConnectionException(this.code, {this.message});

  final ConnectionError code;
  final String? message;

  @override
  String toString() {
    final details = message == null ? '' : ': $message';
    return 'ConnectionException(${code.name})$details';
  }
}
