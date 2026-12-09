import 'package:dio/dio.dart';

import '../config/app_config.dart';
import 'api_gateway.dart';

/// Dio implementation of [ApiGateway].
class DioApiGateway implements ApiGateway {
  DioApiGateway({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: AppConfig.baseUrl,
              connectTimeout: AppConfig.connectTimeout,
              receiveTimeout: AppConfig.receiveTimeout,
              headers: const {'Accept': 'application/json'},
            ),
          );

  final Dio _dio;

  @override
  Future<List<Map<String, dynamic>>> fetchServices() async {
    final response = await _dio.get<dynamic>('/services');
    final data = response.data;

    // Accept a list or {data: []} / {services: []}.
    final List<dynamic> list;
    if (data is List) {
      list = data;
    } else if (data is Map && data['data'] is List) {
      list = data['data'] as List;
    } else if (data is Map && data['services'] is List) {
      list = data['services'] as List;
    } else {
      throw const FormatException('Unexpected /services response shape');
    }

    return list
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }
}
