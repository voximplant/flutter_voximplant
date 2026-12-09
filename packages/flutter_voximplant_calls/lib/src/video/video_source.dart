import 'video_source_state.dart';

/// A source of video frames.
abstract class VideoSource {
  /// The video source state stream.
  Stream<VideoSourceState> get state;
}
