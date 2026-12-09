class AppConfig {
  static const String appName = 'Delti';
  static const String baseUrl =
      'https://api.delti.dz/v1'; // Replace with backend URL
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);
}
