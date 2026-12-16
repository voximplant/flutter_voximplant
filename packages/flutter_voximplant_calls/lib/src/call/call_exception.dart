part of '../../flutter_voximplant_calls.dart';

/// Failure thrown by a call method.
class CallException implements Exception {
  /// Creates an exception with [code] and an optional [message].
  CallException(this.code, {this.message});

  /// Machine-readable reason the method failed.
  final CallError code;

  /// Details from the platform, when it provided any.
  final String? message;

  @override
  String toString() {
    final details = message == null ? '' : ': $message';
    return 'CallException(${code.name})$details';
  }
}
