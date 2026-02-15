class AppConfig {
  // Get this from typing 'ipconfig' on your laptop
  static const String serverIp = "192.168.190.91";

  // Endpoints
  static const String httpBaseUrl = "http://$serverIp:3000";
  static const String wsBaseUrl = "ws://$serverIp:8080";
}
