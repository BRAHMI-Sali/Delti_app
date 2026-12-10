import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String localWifiIp = '172.30.104.165';
  static const int port = 8080;

  static const bool useUsbTunnel = false;
  static const bool usePhysicalDevice = false;

  static String get baseUrl {
    if (kIsWeb) return 'http://127.0.0.1:$port';
    if (useUsbTunnel) return 'http://127.0.0.1:$port';
    if (usePhysicalDevice) return 'http://$localWifiIp:$port';
    if (Platform.isAndroid) return 'http://10.0.2.2:$port';
    return 'http://127.0.0.1:$port';
  }
}