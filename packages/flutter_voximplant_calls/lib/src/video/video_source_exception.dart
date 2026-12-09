/// Failure of a video source operation.
class VideoSourceException implements Exception {
  VideoSourceException(this.code, {this.message});

  /// Failure code reported by the platform.
  final VideoSourceErrorCode code;

  /// Platform message, when one was provided.
  final String? message;

  @override
  String toString() {
    final message = this.message;
    if (message == null) {
      return 'VideoSourceException($code)';
    }
    return 'VideoSourceException($code): $message';
  }
}

/// Video source failure reported by a platform.
enum VideoSourceErrorCode {
  /// The video source is not initialized.
  ///
  /// Android only.
  notInitialized,

  /// The camera failed for a reason that has no more specific code.
  ///
  /// Android only.
  cameraError,

  /// Camera not found.
  cameraNotFound,

  /// Camera permission is missing.
  permissionRequired,

  /// The capturing has been interrupted, or the operation was interrupted by another operation
  interrupted,

  /// The camera is already used by another capture session.
  ///
  /// iOS only.
  deviceAlreadyUsedByAnotherSession,

  /// Another application is using the camera.
  ///
  /// iOS only.
  deviceInUseByAnotherApplication,

  /// The camera could not be configured for the requested capture.
  ///
  /// iOS only.
  failedToConfigureInput,

  /// Capture failed to start.
  ///
  /// iOS only.
  failedToStart,

  /// An internal failure.
  internalError,

  /// System media services failed.
  ///
  /// iOS only.
  mediaServicesFailure,

  /// System media services were reset.
  ///
  /// iOS only.
  mediaServicesWereReset,

  /// The platform ran out of memory while processing media.
  ///
  /// iOS only.
  outOfMemory,
}
