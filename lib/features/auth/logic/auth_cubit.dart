import 'package:flutter_bloc/flutter_bloc.dart';

import '../../client/presentation/logic/client_logic.dart';
import '../../client/data/models/service_model.dart';
import '../../../core/database/local_store.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required AuthRepository authRepository,
    LocalStore? localStore,
  })  : _authRepository = authRepository,
        _localStore = localStore,
        super(const AuthInitial());

  final AuthRepository _authRepository;
  final LocalStore? _localStore;
  UserModel? _pendingUser;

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
      final storedUser = await _authRepository.restoreSession();
      if (storedUser == null) {
        emit(const Unauthenticated());
        return;
      }

      final user = await _authRepository.validateProviderSession(storedUser);
      if (user != null) {
        await _syncClientSession(user);
        emit(Authenticated(user));
      } else {
        await ClientLogic.logout();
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
    ServiceModel? providerService,
  }) async {
    emit(const AuthLoading());
    try {
      final response = await _authRepository.register(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
        role: role,
        providerService: providerService,
      );
      final pendingUser = UserModel(
        id: '',
        fullName: fullName.trim(),
        email: email.trim(),
        phone: phone.trim(),
        role: role,
        service: providerService,
        serviceId: providerService?.id.isNotEmpty == true ? providerService!.id : null,
      );
      _pendingUser = pendingUser;
      emit(
        AuthOtpRequired(
          email: email.trim(),
          pendingUser: pendingUser,
          message: (response['message'] ?? 'Verification code sent to your email.').toString(),
          cooldownSeconds: (response['cooldownSeconds'] as num?)?.toInt() ?? 60,
        ),
      );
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
      final verifiedUser = await _authRepository.verifyOtp(
        email: email,
        code: code,
      );
      final pendingUser = _pendingUser;
      final user = pendingUser == null
          ? verifiedUser
          : verifiedUser.copyWith(
              fullName: verifiedUser.fullName.isNotEmpty
                  ? verifiedUser.fullName
                  : pendingUser.fullName,
              email: verifiedUser.email.isNotEmpty
                  ? verifiedUser.email
                  : pendingUser.email,
              phone: verifiedUser.phone.isNotEmpty
                  ? verifiedUser.phone
                  : pendingUser.phone,
              role: pendingUser.role,
              serviceId: verifiedUser.serviceId ?? pendingUser.serviceId,
              service: verifiedUser.service ?? pendingUser.service,
            );
      _pendingUser = null;
      await _syncClientSession(user);
      emit(Authenticated(user));
    } catch (e) {
      emit(AuthError(_cleanError(e)));
    }
  }

  /// Requests a new OTP code email for [email].
  Future<void> resendOtp({required String email}) async {
    try {
      final response = await _authRepository.resendOtp(email: email);
      emit(
        AuthOtpResent(
          email: email.trim(),
          message: (response['message'] ?? 'A new verification code was sent.').toString(),
          cooldownSeconds: (response['cooldownSeconds'] as num?)?.toInt() ?? 60,
        ),
      );
    } catch (e) {
      emit(AuthError(_cleanError(e)));
    }
  }

  /// Permanently deletes the account and clears local credentials.
  Future<String?> deleteAccount({required String password}) async {
    try {
      await _authRepository.deleteAccount(password: password);
      _pendingUser = null;
      await _localStore?.clearAll();
      await ClientLogic.logout();
      emit(const Unauthenticated());
      return null;
    } catch (e) {
      return _cleanError(e);
    }
  }

  /// Signs out and clears stored credentials.
  Future<void> logout() async {
    _pendingUser = null;
    await _authRepository.logout();
    await _localStore?.clearAll();
    await ClientLogic.logout();
    emit(const Unauthenticated());
  }

  static String _cleanError(Object error) {
    final text = error.toString();
    return text.startsWith('Exception: ') ? text.substring(11) : text;
  }
}