import 'video_source_exception.dart';

sealed class VideoSourceState {
  const VideoSourceState();
}

/// This is the initial state of a video source.
final class Idle extends VideoSourceState {
  const Idle();
}

/// The video source has started.
final class Started extends VideoSourceState {
  const Started();
}

/// The video source has stopped.
final class Stopped extends VideoSourceState {
  /// Creates a stopped state with the [reason] the platform reported.
  const Stopped({required this.reason});

  /// The reason why the video source stopped.
  final VideoSourceStopReason reason;
}

/// The video source has failed.
final class Failed extends VideoSourceState {
  /// Creates a failed state from the [code] and optional [message].
  const Failed({required this.code, this.message});

  /// The error code reported by the video source.
  final VideoSourceErrorCode code;

  /// The error message reported by the video source, when one was provided.
  final String? message;
}

/// The reason why the video source stopped.
enum VideoSourceStopReason {
  /// The video source stopped because of a user action.
  normal,

  /// The video source stopped because of the operating system.
  bySystem,

  /// Capture stopped because of an internal failure.
  internalError,
}
