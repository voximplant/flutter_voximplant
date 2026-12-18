/// @docImport 'client.dart';
library;

/// Reason a push notification has expired.
enum PushExpiredReason {
  /// Unknown reason.
  unknown,

  /// Call session has been terminated in the Voximplant cloud.
  sessionTerminated,

  /// Call is not found. This can happen if the push notification payload is intended for another user, not the currently logged-in user.
  callNotFound,

  /// Call has been accepted on another device.
  answeredElsewhere,

  /// Call has already ended. For example, the call may have been declined on another device or ended by the caller.
  callAlreadyEnded,

  /// Call could not be created.
  callNotCreated,

  /// Feedback payload is invalid. This can happen if the push notification payload has been modified before passing it to the SDK.
  feedbackPayloadInvalid,
}

/// Triggered when an incoming call push notification expires.
final class PushExpired {
  /// Creates [PushExpired] for [uuid] with [reason].
  PushExpired({required this.uuid, required this.reason});

  /// Request UUID associated with the expired push notification, matching the value returned by [Client.handlePushNotification].
  final String uuid;

  /// Reason the push notification has expired.
  final PushExpiredReason reason;
}
