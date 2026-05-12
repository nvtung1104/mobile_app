import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  /// Xin quyền mic + camera cho tính năng Lồng tiếng
  /// Trả về true nếu cả 2 đều được cấp
  static Future<PermissionResult> requestDubbingPermissions() async {
    final mic    = await Permission.microphone.request();
    final camera = await Permission.camera.request();

    if (mic.isGranted && camera.isGranted) {
      return PermissionResult.granted;
    }

    if (mic.isPermanentlyDenied || camera.isPermanentlyDenied) {
      return PermissionResult.permanentlyDenied;
    }

    return PermissionResult.denied;
  }

  /// Kiểm tra trạng thái hiện tại (không xin lại)
  static Future<bool> hasDubbingPermissions() async {
    final mic    = await Permission.microphone.status;
    final camera = await Permission.camera.status;
    return mic.isGranted && camera.isGranted;
  }

  /// Mở cài đặt app để user tự cấp quyền
  static Future<void> openSettings() async {
    await openAppSettings();
  }
}

enum PermissionResult {
  granted,
  denied,
  permanentlyDenied,
}
