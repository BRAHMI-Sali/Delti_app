import 'api_config.dart';

class AppConfig {
  static const String appName = 'Delti';

  /// Single source of truth for the API base URL.
  static String get baseUrl => ApiConfig.baseUrl;

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);
}
