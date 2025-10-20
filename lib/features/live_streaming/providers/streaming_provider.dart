import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../models/overlay_model.dart';
import '../models/stream_config.dart';
import '../../../services/rtmp_service.dart';
import '../../../core/utils/permission_handler.dart';

final streamingProvider = ChangeNotifierProvider<StreamingProvider>((ref) {
  return StreamingProvider();
});

class StreamingProvider extends ChangeNotifier {
  // Camera
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  int _selectedCameraIndex = 0;
  bool _isCameraInitialized = false;

  // Streaming
  final RtmpService _rtmpService = RtmpService();
  bool _isStreaming = false;
  bool _isAudioMuted = false;
  bool _isVideoPaused = false;
  String _rtmpUrl = '';

  // Overlay
  OverlayModel? _overlay;
  final ImagePicker _imagePicker = ImagePicker();

  // Loading
  bool _isLoading = false;

  // Getters
  CameraController? get cameraController => _cameraController;
  bool get isCameraInitialized => _isCameraInitialized;
  bool get isStreaming => _isStreaming;
  bool get isAudioMuted => _isAudioMuted;
  bool get isVideoPaused => _isVideoPaused;
  OverlayModel? get overlay => _overlay;
  bool get isLoading => _isLoading;
  String get rtmpUrl => _rtmpUrl;
  bool get hasOverlay => _overlay != null;
  bool get isOverlayConfirmed => _overlay?.isConfirmed ?? false;

  Future<void> initializeCamera() async {
    try {
      _setLoading(true);

      // Request permissions
      final hasPermissions = await AppPermissionHandler.requestAllPermissions();
      if (!hasPermissions) {
        throw Exception('Permissions not granted');
      }

      // Get available cameras
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        throw Exception('No cameras found');
      }

      // Initialize camera controller
      await _initializeCameraController(_selectedCameraIndex);

      _isCameraInitialized = true;
    } catch (e) {
      print('Error initializing camera: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _initializeCameraController(int cameraIndex) async {
    // Dispose previous controller
    await _cameraController?.dispose();

    _cameraController = CameraController(
      _cameras[cameraIndex],
      ResolutionPreset.high,
      enableAudio: true,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    await _cameraController!.initialize();
    notifyListeners();
  }

  Future<void> switchCamera() async {
    if (_cameras.length < 2) return;

    try {
      _setLoading(true);
      _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
      await _initializeCameraController(_selectedCameraIndex);
    } catch (e) {
      print('Error switching camera: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  void setRtmpUrl(String url) {
    _rtmpUrl = url;
    notifyListeners();
  }

  Future<void> startStreaming() async {
    if (_rtmpUrl.isEmpty || _cameraController == null) return;

    try {
      _setLoading(true);
      await _rtmpService.startStreaming(_rtmpUrl, _cameraController!);
      _isStreaming = true;
      notifyListeners();
    } catch (e) {
      print('Error starting streaming: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> stopStreaming() async {
    try {
      _setLoading(true);
      await _rtmpService.stopStreaming();
      _isStreaming = false;
      _isAudioMuted = false;
      _isVideoPaused = false;
      notifyListeners();
    } catch (e) {
      print('Error stopping streaming: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> toggleAudio() async {
    try {
      await _rtmpService.toggleAudio();
      _isAudioMuted = _rtmpService.isAudioMuted;
      notifyListeners();
    } catch (e) {
      print('Error toggling audio: $e');
    }
  }

  Future<void> toggleVideo() async {
    try {
      await _rtmpService.toggleVideo();
      _isVideoPaused = _rtmpService.isVideoPaused;
      notifyListeners();
    } catch (e) {
      print('Error toggling video: $e');
    }
  }

  Future<void> pickOverlayImage() async {
    try {
      final hasPermission =
          await AppPermissionHandler.requestStoragePermission();
      if (!hasPermission) {
        throw Exception('Storage permission not granted');
      }

      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );

      if (image != null) {
        _overlay = OverlayModel(
          imageFile: File(image.path),
          position: const Offset(50, 50),
          scale: 1.0,
          isConfirmed: false,
        );
        notifyListeners();
      }
    } catch (e) {
      print('Error picking overlay image: $e');
      rethrow;
    }
  }

  void updateOverlayPosition(Offset position) {
    if (_overlay != null) {
      _overlay = _overlay!.copyWith(position: position);
      notifyListeners();
    }
  }

  void confirmOverlay() {
    if (_overlay != null) {
      _overlay = _overlay!.copyWith(isConfirmed: true);
      notifyListeners();
    }
  }

  void cancelOverlay() {
    _overlay = null;
    notifyListeners();
  }

  void removeOverlay() {
    _overlay = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _rtmpService.dispose();
    super.dispose();
  }
}
