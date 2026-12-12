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
          connectTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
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
          final data = e.response?.data;
          final backendMessage = data is Map
              ? (data['message'] ?? data['error'] ?? data['detail'])?.toString()
              : null;

          String readableError;
          if (backendMessage != null && backendMessage.trim().isNotEmpty) {
            readableError = backendMessage;
          } else if (e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.sendTimeout ||
              e.type == DioExceptionType.receiveTimeout) {
            readableError = 'The server is taking too long to respond. Please try again.';
          } else if (e.type == DioExceptionType.connectionError) {
            readableError = 'Cannot reach Delti server. Check your internet or server status.';
          } else {
            readableError = 'Server error (${e.response?.statusCode ?? 'network'})';
          }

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
  Future<Map<String, dynamic>> deleteAccount({required String password}) async {
    final res = await _dio.delete('/auth/account', data: {'password': password});
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future<List> fetchServices() async {
    final res = await _dio.get('/services');
    return List.from(res.data as List);
  }

  @override
  Future login({required String email, required String password}) async {
    final res = await _dio.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String role,
    Map<String, dynamic>? providerService,
  }) async {
    final res = await _dio.post(
      '/auth/register',
      data: {
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'password': password,
        'role': role,
        if (providerService != null) 'service': providerService,
      },
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future<Map<String, dynamic>> fetchProviderAccount() async {
    final res = await _dio.get('/providers/me');
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future<Map<String, dynamic>> updateProviderAccount({
    required Map<String, dynamic> provider,
    required Map<String, dynamic> service,
  }) async {
    final res = await _dio.patch(
      '/providers/me',
      data: {'provider': provider, 'service': service},
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future verifyOtp({required String email, required String code}) async {
    final res = await _dio.post(
      '/auth/verify-otp',
      data: {'email': email, 'otp': code},
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future resendOtp({required String email}) async {
    final res = await _dio.post('/auth/resend-otp', data: {'email': email});
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future updateQueue({
    required String serviceId,
    required int nowServing,
    required int waitingCount,
    required bool isQueueActive,
  }) async {
    final res = await _dio.patch(
      '/services/$serviceId/queue',
      data: {
        'nowServing': nowServing,
        'waitingCount': waitingCount,
        'isQueueActive': isQueueActive,
      },
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future<Map<String, dynamic>> fetchProviderQueue({
    required String serviceId,
  }) async {
    final res = await _dio.get('/services/$serviceId/queue');
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future<Map<String, dynamic>> updateProviderQueueSettings({
    required String serviceId,
    required Map<String, dynamic> settings,
    required String idempotencyKey,
  }) async {
    final res = await _dio.patch(
      '/services/$serviceId/queue/settings',
      data: settings,
      options: Options(headers: {'Idempotency-Key': idempotencyKey}),
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future<Map<String, dynamic>> addProviderVisitor({
    required String serviceId,
    required String name,
    required String type,
    required String idempotencyKey,
  }) async {
    final res = await _dio.post(
      '/services/$serviceId/tickets/walk-in',
      data: {'name': name, 'type': type},
      options: Options(headers: {'Idempotency-Key': idempotencyKey}),
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future<Map<String, dynamic>> callProviderNext({
    required String serviceId,
    required String idempotencyKey,
  }) async {
    final res = await _dio.post(
      '/services/$serviceId/queue/call-next',
      options: Options(headers: {'Idempotency-Key': idempotencyKey}),
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future<Map<String, dynamic>> skipProviderNext({
    required String serviceId,
    required String idempotencyKey,
  }) async {
    final res = await _dio.post(
      '/services/$serviceId/queue/skip-next',
      options: Options(headers: {'Idempotency-Key': idempotencyKey}),
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future<Map<String, dynamic>> skipProviderVisitor({
    required String serviceId,
    required String visitorId,
    required String idempotencyKey,
  }) async {
    final res = await _dio.post(
      '/services/$serviceId/tickets/$visitorId/skip',
      options: Options(headers: {'Idempotency-Key': idempotencyKey}),
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future bookTicket({required String serviceId, String? guestName}) async {
    final userId = await _storage.getUserId();
    final guestDeviceId = userId == null
        ? await _storage.getOrCreateGuestDeviceId()
        : null;

    final res = await _dio.post(
      '/tickets/book',
      data: {
        'serviceId': serviceId,
        if (userId != null) 'userId': userId,
        if (guestDeviceId != null) 'guestDeviceId': guestDeviceId,
        if (guestName != null && guestName.isNotEmpty) 'guestName': guestName,
      },
    );
    return Map<String, dynamic>.from(res.data as Map);
  }

  @override
  Future<List> fetchMyTickets() async {
    final userId = await _storage.getUserId();
    final guestDeviceId = userId == null
        ? await _storage.getOrCreateGuestDeviceId()
        : null;

    final res = await _dio.get(
      '/tickets/my',
      queryParameters: {
        if (guestDeviceId != null) 'guestDeviceId': guestDeviceId,
      },
    );
    return List.from(res.data as List);
  }

  @override
  Future cancelTicket(String ticketId) async {
    final userId = await _storage.getUserId();
    final guestDeviceId = userId == null
        ? await _storage.getOrCreateGuestDeviceId()
        : null;

    final res = await _dio.post(
      '/tickets/$ticketId/cancel',
      data: {if (guestDeviceId != null) 'guestDeviceId': guestDeviceId},
    );
    return Map<String, dynamic>.from(res.data as Map);
  }
}
