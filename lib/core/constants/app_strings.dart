class AppStrings {
  AppStrings._();

  static const String appName = 'RTMP Streamer';
  static const String live = 'LIVE';
  static const String goLive = 'GO LIVE';
  static const String stopLive = 'STOP LIVE';
  static const String addOverlay = 'Add Overlay';
  static const String confirmOverlay = 'Confirm';
  static const String cancelOverlay = 'Cancel';
  static const String enterRtmpUrl = 'Enter RTMP URL';
  static const String rtmpUrlHint = 'rtmp://your-server.com/live/stream-key';
  static const String start = 'Start';
  static const String cancel = 'Cancel';
  static const String switchCamera = 'Switch Camera';
  static const String toggleAudio = 'Toggle Audio';
  static const String pauseResume = 'Pause/Resume';
  
  // Error Messages
  static const String cameraPermissionDenied = 'Camera permission denied';
  static const String micPermissionDenied = 'Microphone permission denied';
  static const String storagePermissionDenied = 'Storage permission denied';
  static const String failedToInitialize = 'Failed to initialize camera';
  static const String failedToStartStream = 'Failed to start streaming';
  static const String failedToStopStream = 'Failed to stop streaming';
  static const String invalidRtmpUrl = 'Please enter a valid RTMP URL';
  static const String noOverlaySelected = 'No overlay selected';
}