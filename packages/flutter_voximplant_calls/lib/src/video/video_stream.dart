import 'dart:async';

import 'package:flutter/services.dart';

import '../pigeon/video_stream_messages.g.dart';
import '../vicalls.dart';
import 'video_source.dart';
import 'video_source_exception.dart';

part 'local_video_stream.dart';
part 'remote_video_stream.dart';

sealed class VideoStream {
  /// Video stream id.
  String get id;
}
