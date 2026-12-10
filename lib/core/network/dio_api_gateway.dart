import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../database/session_storage.dart';
import 'api_gateway.dart';

class DioApiGateway implements ApiGateway {
  final Dio _dio;
  final SessionStorage _storage;

  DioApiGateway(this._storage)
      : _dio = Dio(
          BaseOptions(
            baseUrl: ApiConfig.baseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
            headers: {'Content-Type': 'application/json'},
          ),
        ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          final backendMessage = e.response?.data is Map
              ? e.response?.data['message']?.toString()
              : null;

          final readableError = backendMessage ??
              (e.type == DioExceptionType.connectionTimeout ||
                      e.type == DioExceptionType.connectionError
                  ? 'Cannot reach Delti server. Check your internet or server status.'
                  : 'Server error (${e.response?.statusCode ?? 'network'})');

          return handler.reject(
            DioException(
              requestOptions: e.requestOptions,
              response: e.response,
              type: e.type,
              error: readableError,
            ),
          );
        },
      ),
    );
  }

  @override
  Future<List> fetchServices() async {
    final res = await _dio.get('/services');
    return List.from(res.data as List);
  }

  @override
  Future login({
    required String email,
    required String password,
  }) async {
    final res = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    final res = await _dio.post('/auth/register', data: {
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'password': password,
      'role': role,
    });
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future verifyOtp({
    required String email,
    required String code,
  }) async {
    final res = await _dio.post('/auth/verify-otp', data: {
      'email': email,
      'otp': code,
    });
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future resendOtp({
    required String email,
  }) async {
    final res = await _dio.post('/auth/resend-otp', data: {
      'email': email,
    });
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future updateQueue({
    required String serviceId,
    required int nowServing,
    required int waitingCount,
    required bool isQueueActive,
  }) async {
    final res = await _dio.patch('/services/$serviceId/queue', data: {
      'nowServing': nowServing,
      'waitingCount': waitingCount,
      'isQueueActive': isQueueActive,
    });
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future bookTicket({
    required String serviceId,
    String? guestName,
  }) async {
    final userId = await _storage.getUserId();
    final guestDeviceId =
        userId == null ? await _storage.getOrCreateGuestDeviceId() : null;

    final res = await _dio.post('/tickets/book', data: {
      'serviceId': serviceId,
      if (userId != null) 'userId': userId,
      if (guestDeviceId != null) 'guestDeviceId': guestDeviceId,
      if (guestName != null && guestName.isNotEmpty) 'guestName': guestName,
    });
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future<List> fetchMyTickets() async {
    final userId = await _storage.getUserId();
    final guestDeviceId =
        userId == null ? await _storage.getOrCreateGuestDeviceId() : null;

    final res = await _dio.get('/tickets/my', queryParameters: {
      if (guestDeviceId != null) 'guestDeviceId': guestDeviceId,
    });
    return List.from(res.data as List);
  }

  @override
  Future cancelTicket(String ticketId) async {
    final userId = await _storage.getUserId();
    final guestDeviceId =
        userId == null ? await _storage.getOrCreateGuestDeviceId() : null;

    final res = await _dio.post('/tickets/$ticketId/cancel', data: {
      if (guestDeviceId != null) 'guestDeviceId': guestDeviceId,
    });
    return Map<String, dynamic>.from(res.data as Map);
  }
}