import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

class RtmpService {
  CameraController? _cameraController;
  bool _isStreaming = false;
  bool _isAudioMuted = false;
  bool _isVideoPaused = false;

  // For custom RTMP implementation
  StreamController<Uint8List>? _videoStreamController;
  StreamController<Uint8List>? _audioStreamController;

  bool get isStreaming => _isStreaming;
  bool get isAudioMuted => _isAudioMuted;
  bool get isVideoPaused => _isVideoPaused;

  Future<void> initialize() async {
    _videoStreamController = StreamController<Uint8List>.broadcast();
    _audioStreamController = StreamController<Uint8List>.broadcast();
  }

  Future<void> startStreaming(
    String rtmpUrl,
    CameraController cameraController,
  ) async {
    try {
      _cameraController = cameraController;

      // Start image streaming from camera
      await _cameraController?.startImageStream((CameraImage image) {
        if (_isStreaming && !_isVideoPaused) {
          _processFrame(image);
        }
      });

      _isStreaming = true;

      // Here you would typically send the stream to RTMP server
      // For production, you'd use platform channels to native RTMP libraries
      _startRtmpConnection(rtmpUrl);

      print('✅ Streaming started to: $rtmpUrl');
    } catch (e) {
      print('❌ Error starting stream: $e');
      rethrow;
    }
  }

  void _processFrame(CameraImage image) {
    // Process camera frames
    // In production, you'd encode these frames and send to RTMP server
    try {
      // Convert CameraImage to bytes if needed
      // This is where you'd integrate with native RTMP encoder
    } catch (e) {
      print('Error processing frame: $e');
    }
  }

  void _startRtmpConnection(String rtmpUrl) {
    // This is where you'd establish RTMP connection
    // For production, implement platform channels to use native RTMP libraries
    // like librtmp (Android) or HaishinKit (iOS)
    print('RTMP URL: $rtmpUrl');

    // Parse RTMP URL
    final serverUrl = _extractServerUrl(rtmpUrl);
    final streamKey = _extractStreamKey(rtmpUrl);

    print('Server: $serverUrl, Key: $streamKey');
  }

  Future<void> stopStreaming() async {
    try {
      await _cameraController?.stopImageStream();
      _isStreaming = false;
      _isVideoPaused = false;
      _isAudioMuted = false;
      print('✅ Streaming stopped');
    } catch (e) {
      print('❌ Error stopping stream: $e');
      rethrow;
    }
  }

  Future<void> toggleAudio() async {
    try {
      _isAudioMuted = !_isAudioMuted;
      // In production, you'd mute/unmute the audio stream
      print('Audio ${_isAudioMuted ? "muted" : "unmuted"}');
    } catch (e) {
      print('Error toggling audio: $e');
    }
  }

  Future<void> toggleVideo() async {
    try {
      _isVideoPaused = !_isVideoPaused;
      // In production, you'd pause/resume the video stream
      print('Video ${_isVideoPaused ? "paused" : "resumed"}');
    } catch (e) {
      print('Error toggling video: $e');
    }
  }

  String _extractServerUrl(String rtmpUrl) {
    try {
      final uri = Uri.parse(rtmpUrl);
      final pathSegments = uri.pathSegments;

      if (pathSegments.isEmpty) return rtmpUrl;

      final path = pathSegments.sublist(0, pathSegments.length - 1).join('/');
      return '${uri.scheme}://${uri.host}${uri.hasPort ? ':${uri.port}' : ''}/$path';
    } catch (e) {
      return rtmpUrl;
    }
  }

  String _extractStreamKey(String rtmpUrl) {
    try {
      final uri = Uri.parse(rtmpUrl);
      return uri.pathSegments.isNotEmpty ? uri.pathSegments.last : '';
    } catch (e) {
      return '';
    }
  }

  void dispose() {
    _videoStreamController?.close();
    _audioStreamController?.close();
  }
}
