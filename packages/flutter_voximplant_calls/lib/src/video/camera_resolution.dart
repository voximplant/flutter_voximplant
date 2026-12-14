/// Camera resolution supported by a camera device.
class CameraResolution {
  const CameraResolution({required this.width, required this.height});

  /// Low resolution.
  static const CameraResolution low = CameraResolution(width: 320, height: 240);

  /// Medium resolution.
  static const CameraResolution medium = CameraResolution(
    width: 640,
    height: 480,
  );

  /// High resolution.
  static const CameraResolution high = CameraResolution(
    width: 1280,
    height: 720,
  );

  /// Camera resolution width.
  final int width;

  /// Camera resolution height.
  final int height;

  @override
  bool operator ==(Object other) {
    return other is CameraResolution &&
        other.width == width &&
        other.height == height;
  }

  @override
  int get hashCode => Object.hash(width, height);

  @override
  String toString() => 'CameraResolution($width×$height)';
}
