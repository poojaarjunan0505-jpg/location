class ApiConfig {
  /// Android Emulator reaches host localhost:5000 via 10.0.2.2.
  /// For a physical phone on the same Wi-Fi, change this in Settings to your PC's LAN IP.
  /// For Chrome/Web, change to http://localhost:5000/api.
  static String baseUrl = 'http://10.0.2.2:5000/api';
  static String socketUrl = 'http://10.0.2.2:5000';

  static const String appName = 'GPS Track';
  static const String appMonogram = 'GT';
  static const String appVersion = '1.0.0';
}
