/// Types of video scaling
enum VideoScaleType {
  /// Video frame is scaled to be fit the size of the view by maintaining the aspect ratio.
  fit,

  /// Video frame is scaled to fill the size of the view by maintaining the aspect ratio. Some portion of the video frame may be clipped.
  fill,
}
