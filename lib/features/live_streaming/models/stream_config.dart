import 'package:camera/camera.dart' as camera;

class StreamConfig {
  final String rtmpUrl;
  final int videoBitrate;
  final int audioBitrate;
  final int fps;
  final camera.ResolutionPreset resolution;

  const StreamConfig({
    required this.rtmpUrl,
    this.videoBitrate = 2000000, // 2 Mbps
    this.audioBitrate = 128000, // 128 kbps
    this.fps = 30,
    this.resolution = camera.ResolutionPreset.high,
  });

  StreamConfig copyWith({
    String? rtmpUrl,
    int? videoBitrate,
    int? audioBitrate,
    int? fps,
    camera.ResolutionPreset? resolution,
  }) {
    return StreamConfig(
      rtmpUrl: rtmpUrl ?? this.rtmpUrl,
      videoBitrate: videoBitrate ?? this.videoBitrate,
      audioBitrate: audioBitrate ?? this.audioBitrate,
      fps: fps ?? this.fps,
      resolution: resolution ?? this.resolution,
    );
  }
}
