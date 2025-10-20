import 'package:permission_handler/permission_handler.dart';

class AppPermissionHandler {
  static Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  static Future<bool> requestMicrophonePermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  static Future<bool> requestStoragePermission() async {
    if (await Permission.photos.isGranted) return true;

    final status = await Permission.photos.request();
    return status.isGranted;
  }

  static Future<bool> requestAllPermissions() async {
    final permissions = await [
      Permission.camera,
      Permission.microphone,
      Permission.photos,
    ].request();

    return permissions[Permission.camera]!.isGranted &&
        permissions[Permission.microphone]!.isGranted &&
        (permissions[Permission.photos]!.isGranted ||
            permissions[Permission.photos]!.isLimited);
  }

  static Future<bool> checkAllPermissions() async {
    return await Permission.camera.isGranted &&
        await Permission.microphone.isGranted;
  }
}
