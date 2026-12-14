import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../pigeon/video_source_messages.g.dart';
import 'video_scale_type.dart';
import 'video_stream.dart';

const String _viewType = 'com.voximplant.flutter_voximplant/video_view';

/// View that renders a video stream.
class VideoView extends StatefulWidget {
  /// Creates a view for [videoStream].
  const VideoView({
    super.key,
    required this.videoStream,
    this.scaleType = VideoScaleType.fit,
  });

  /// Video stream to be rendered.
  final VideoStream videoStream;

  /// Scale type to be applied to the view. The default value is [VideoScaleType.fit].
  final VideoScaleType scaleType;

  @override
  State<VideoView> createState() => _VideoViewState();
}

class _VideoViewState extends State<VideoView> {
  VideoViewHostApi? _host;

  @override
  void didUpdateWidget(VideoView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoStream.id != widget.videoStream.id) {
      _sendStream();
    } else if (oldWidget.scaleType != widget.scaleType) {
      unawaited(_host?.setScaleType(_scaleDto));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return const SizedBox.expand();
    }
    final streamId = widget.videoStream.id;
    if (streamId.isEmpty) {
      return const SizedBox.expand();
    }
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => AndroidView(
        viewType: _viewType,
        onPlatformViewCreated: _onPlatformViewCreated,
      ),
      TargetPlatform.iOS => UiKitView(
        viewType: _viewType,
        onPlatformViewCreated: _onPlatformViewCreated,
      ),
      TargetPlatform.macOS => AppKitView(
        viewType: _viewType,
        onPlatformViewCreated: _onPlatformViewCreated,
      ),
      _ => const SizedBox.expand(),
    };
  }

  VideoScaleTypeDto get _scaleDto => switch (widget.scaleType) {
    VideoScaleType.fit => VideoScaleTypeDto.fit,
    VideoScaleType.fill => VideoScaleTypeDto.fill,
  };

  void _sendStream() {
    final host = _host;
    if (host == null) {
      return;
    }
    unawaited(host.setStream(widget.videoStream.id));
    unawaited(host.setScaleType(_scaleDto));
  }

  void _onPlatformViewCreated(int viewId) {
    final suffix = '$viewId';
    _host = VideoViewHostApi(messageChannelSuffix: suffix);
    _sendStream();
  }
}
