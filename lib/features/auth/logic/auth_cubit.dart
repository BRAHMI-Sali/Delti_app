import 'package:flutter_bloc/flutter_bloc.dart';

import '../../client/presentation/logic/client_logic.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const AuthInitial());

  final AuthRepository _authRepository;

  Future<void> _syncClientSession(UserModel user) async {
    await ClientLogic.setSession(
      token: user.token,
      userData: {
        'id': user.id,
        'fullName': user.fullName,
        'email': user.email,
        'phone': user.phone,
        'role': user.role.value,
      },
    );
  }

  /// Called on SplashScreen startup to restore any saved session.
  Future<void> checkSession() async {
    emit(const AuthLoading());
    try {
      final user = await _authRepository.restoreSession();
      if (user != null) {
        await _syncClientSession(user);
        emit(Authenticated(user));
      } else {
        emit(const Unauthenticated());
      }
    } catch (_) {
      emit(const Unauthenticated());
    }
  }

  /// Authenticates an existing user.
  Future<void> login({
    required String email,
    required String password,
  }) async {
    emit(const AuthLoading());
    try {
      final user = await _authRepository.login(
        email: email,
        password: password,
      );
      await _syncClientSession(user);
      emit(Authenticated(user));
    } catch (e) {
      emit(AuthError(_cleanError(e)));
    }
  }

  /// Registers a new Client or Provider account.
  Future<void> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    UserRole role = UserRole.client,
  }) async {
    emit(const AuthLoading());
    try {
      final user = await _authRepository.register(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
        role: role,
      );
      if (user.token.isNotEmpty) {
        await _syncClientSession(user);
        emit(Authenticated(user));
      } else {
        emit(AuthOtpRequired(email: email.trim(), pendingUser: user));
      }
    } catch (e) {
      emit(AuthError(_cleanError(e)));
    }
  }

  /// Confirms the OTP code sent to [email].
  Future<void> verifyOtp({
    required String email,
    required String code,
  }) async {
    emit(const AuthLoading());
    try {
      final user = await _authRepository.verifyOtp(
        email: email,
        code: code,
      );
      await _syncClientSession(user);
      emit(Authenticated(user));
    } catch (e) {
      emit(AuthError(_cleanError(e)));
    }
  }

  /// Requests a new OTP code email for [email].
  Future<void> resendOtp({required String email}) async {
    try {
      await _authRepository.resendOtp(email: email);
    } catch (e) {
      emit(AuthError(_cleanError(e)));
    }
  }

  /// Signs out and clears stored credentials.
  Future<void> logout() async {
    await _authRepository.logout();
    await ClientLogic.logout();
    emit(const Unauthenticated());
  }

  static String _cleanError(Object error) {
    final text = error.toString();
    return text.startsWith('Exception: ') ? text.substring(11) : text;
  }
}