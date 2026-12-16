import 'push_error.dart';

/// Failure while registering, unregistering, or handling a push notification.
class PushException implements Exception {
  /// Creates an exception with a [code] and an optional native [message].
  PushException(this.code, {this.message});

  final PushError code;

  final String? message;

  @override
  String toString() {
    final details = message == null ? '' : ': $message';
    return 'PushException(${code.name})$details';
  }
}
