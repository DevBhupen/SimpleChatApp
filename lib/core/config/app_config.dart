class AppConfig {
  static const String apiBaseUrl = "https://api.example.com";
  static const String wsUrl = "wss://api.exmaple.com/ws";
  static const Duration wsPingInterval = Duration(seconds: 20);
  static const Duration wsReconnectMin = Duration(seconds: 1);
  static const Duration wsReconnectMax = Duration(seconds: 30);
}
