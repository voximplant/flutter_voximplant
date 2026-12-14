part of 'video_stream.dart';

abstract class LocalVideoStream extends VideoStream {
  /// Creates a local stream for [videoSource].
  static Future<LocalVideoStream> create(VideoSource videoSource) {
    return PigeonLocalVideoStream._create(videoSource);
  }

  LocalVideoStream._(this.videoSource);

  final VideoSource videoSource;
}

final class PigeonLocalVideoStream extends LocalVideoStream {
  PigeonLocalVideoStream._(VideoSource videoSource, this._id)
    : super._(videoSource) {
    if (_id.isNotEmpty) {
      _finalizer.attach(this, _id, detach: this);
    }
  }

  static final Finalizer<String> _finalizer = Finalizer((id) {
    if (id.isEmpty) {
      return;
    }
    unawaited(VideoStreamHostApi().releaseLocalVideoStream(id));
  });

  final String _id;

  static Future<PigeonLocalVideoStream> _create(VideoSource videoSource) async {
    if (videoSource is! CameraVideoSource) {
      throw VideoSourceException(
        VideoSourceErrorCode.internalError,
        message: 'LocalVideoStream supports CameraVideoSource.',
      );
    }
    VICalls.ensurePlatformRegistered();
    try {
      final id = await VideoStreamHostApi().createLocalVideoStream();
      return PigeonLocalVideoStream._(videoSource, id);
    } on PlatformException {
      return PigeonLocalVideoStream._(videoSource, '');
    }
  }

  @override
  String get id => _id;
}
