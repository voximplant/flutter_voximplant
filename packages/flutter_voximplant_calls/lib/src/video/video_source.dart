import '../vicalls.dart';
import 'camera_device.dart';
import 'camera_resolution.dart';
import 'pigeon_camera_video_source.dart';
import 'video_source_exception.dart';
import 'video_source_state.dart';

part 'camera_video_source.dart';

/// A source of video frames.
sealed class VideoSource {
  /// The video source state stream.
  Stream<VideoSourceState> get state;
}
