class ApiConfig {
  static String baseUrl = 'http://10.0.2.2:5000/api';
  static String socketUrl = 'http://10.0.2.2:5000';

  /// Replace with your Google Maps API key when switching Live Map to GoogleMap.
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';

  /// Keeps the app running with live-simulated fleet data until backend/MySQL/MQTT are up.
  static bool useMockMode = true;

  static const String appName = 'GPS Track';
  static const String appMonogram = 'GT';
  static const String appVersion = '1.0.0';
}
