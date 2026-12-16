part of '../../flutter_voximplant_calls.dart';

/// Failure of a call method.
///
/// A call that fails while connecting is reported as call state, not as
/// [CallError].
enum CallError {
  /// The call is already in the requested state.
  alreadyInThisState,

  /// The camera required by the operation was not found.
  cameraNotFound,

  /// No call with the given id exists.
  callNotFound,

  /// The client is not logged in, so a call cannot be created.
  clientNotLoggedIn,

  /// The operation is incorrect.
  incorrectOperation,

  /// An internal error occurred.
  internalError,

  /// The operation was interrupted by another operation.
  interrupted,

  /// An argument is invalid.
  invalidArgument,

  /// The call is in a state that does not allow the operation.
  invalidCallState,

  /// The operation is not permitted while media is on hold.
  mediaIsOnHold,

  /// A system permission required by the operation is missing.
  missingPermission,

  /// The operation is not supported on this platform.
  operationIsNotSupported,

  /// The operation was rejected.
  rejected,

  /// The operation was rejected by the user.
  rejectedByUser,

  /// The operation was not completed in time.
  timeout,

  /// The platform reported an error that has no specific code.
  unknown,
}
