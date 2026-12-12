import 'package:dio/dio.dart';

import '../../../../core/database/session_storage.dart';
import '../../../../core/network/api_gateway.dart';
import '../../../client/data/models/service_model.dart';
import '../models/user_model.dart';

class AuthRepository {
  AuthRepository({
    required ApiGateway apiGateway,
    required SessionStorage sessionStorage,
  })  : _apiGateway = apiGateway,
        _sessionStorage = sessionStorage;

  final ApiGateway _apiGateway;
  final SessionStorage _sessionStorage;

  /// Restores an existing session on app startup (SplashScreen).
  Future<UserModel?> restoreSession() async {
    final userMap = await _sessionStorage.getUser();
    if (userMap == null || userMap.isEmpty) return null;
    final user = UserModel.fromMap(userMap);
    return (user.id.isEmpty && user.email.isEmpty) ? null : user;
  }

  /// Authenticates an existing user and persists their session.
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiGateway.login(
        email: email.trim(),
        password: password,
      );
      final user = UserModel.fromMap(
        Map<String, dynamic>.from(response as Map),
      );
      await _sessionStorage.saveSession(user.toMap());
      return user;
    } on DioException catch (e) {
      throw Exception(_extractErrorMessage(e, 'Login failed'));
    }
  }

  /// Registers a new Client or Provider account and triggers OTP email.
  /// Returns backend response payload (message/cooldown/etc).
  Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    UserRole role = UserRole.client,
    ServiceModel? providerService,
  }) async {
    try {
      final response = await _apiGateway.register(
        fullName: fullName.trim(),
        email: email.trim(),
        phone: phone.trim(),
        password: password,
        role: role.value,
        providerService:
            role == UserRole.provider ? providerService?.toMap() : null,
      );
      if (response is Map) {
        return Map<String, dynamic>.from(response);
      }
      return <String, dynamic>{'message': response?.toString() ?? ''};
    } on DioException catch (e) {
      throw Exception(_extractErrorMessage(e, 'Registration failed'));
    }
  }

  /// Verifies the OTP code and saves the active session.
  Future<UserModel> verifyOtp({
    required String email,
    required String code,
  }) async {
    try {
      final response = await _apiGateway.verifyOtp(
        email: email.trim(),
        code: code.trim(),
      );
      final user = UserModel.fromMap(
        Map<String, dynamic>.from(response as Map),
      );
      await _sessionStorage.saveSession(user.toMap());
      return user;
    } on DioException catch (e) {
      throw Exception(_extractErrorMessage(e, 'OTP verification failed'));
    }
  }

  /// Requests a new OTP email for [email].
  Future<Map<String, dynamic>> resendOtp({required String email}) async {
    try {
      final response = await _apiGateway.resendOtp(email: email.trim());
      if (response is Map) {
        return Map<String, dynamic>.from(response);
      }
      return <String, dynamic>{'message': response?.toString() ?? ''};
    } on DioException catch (e) {
      throw Exception(_extractErrorMessage(e, 'Could not resend code'));
    }
  }

  /// Clears stored session credentials.
  Future<void> logout() async {
    await _sessionStorage.clearSession();
  }

  String _extractErrorMessage(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }
    if (e.error != null && e.error.toString().isNotEmpty) {
      return e.error.toString();
    }
    return fallback;
  }
}