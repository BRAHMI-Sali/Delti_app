import 'dart:io';

import 'package:flutter/foundation.dart';

class ApiConfig {
  /// Hosted/production API. Pass at build/run time:
  /// flutter run --dart-define=API_BASE_URL=https://api.yourdomain.com
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  // Local development fallback (used only when API_BASE_URL is not provided).
  static const String localWifiIp = '172.30.104.165';
  static const int port = 8080;
  static const bool useUsbTunnel = false;
  static const bool usePhysicalDevice = false;

  static String get baseUrl {
    final configured = apiBaseUrl.trim();
    if (configured.isNotEmpty) {
      return configured.endsWith('/')
          ? configured.substring(0, configured.length - 1)
          : configured;
    }

    if (kIsWeb) return 'http://127.0.0.1:$port';
    if (useUsbTunnel) return 'http://127.0.0.1:$port';
    if (usePhysicalDevice) return 'http://$localWifiIp:$port';
    if (Platform.isAndroid) return 'http://10.0.2.2:$port';
    return 'http://127.0.0.1:$port';
  }

  /// True when the app points to a configured hosted API.
  static bool get hasHostedApi => apiBaseUrl.trim().isNotEmpty;
}
