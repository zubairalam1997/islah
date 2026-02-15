import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  static Future<void> requestAll() async {
    await [
      Permission.notification,
      Permission.microphone,
      Permission
          .ignoreBatteryOptimizations, // Critical for Android backgrounding
    ].request();
  }
}
