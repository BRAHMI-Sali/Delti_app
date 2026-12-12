
import 'package:equatable/equatable.dart';

import '../data/models/user_model.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Initial state before session check runs.
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Spinner state while restoring session, logging in, registering, or verifying OTP.
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// User is signed in (either client or provider).
class Authenticated extends AuthState {
  const Authenticated(this.user);

  final UserModel user;

  @override
  List<Object?> get props => [user];
}

/// Registration succeeded and awaits OTP verification before full sign-in.
class AuthOtpRequired extends AuthState {
  const AuthOtpRequired({
    required this.email,
    this.pendingUser,
    this.message,
    this.cooldownSeconds = 60,
  });

  final String email;
  final UserModel? pendingUser;
  final String? message;
  final int cooldownSeconds;

  @override
  List<Object?> get props => [email, pendingUser, message, cooldownSeconds];
}

/// OTP was resent successfully (UI can show confirmation/reset timer).
class AuthOtpResent extends AuthState {
  const AuthOtpResent({
    required this.email,
    this.message,
    this.cooldownSeconds = 60,
  });

  final String email;
  final String? message;
  final int cooldownSeconds;

  @override
  List<Object?> get props => [email, message, cooldownSeconds];
}

/// No active session (SplashScreen routes to LoginScreen).
class Unauthenticated extends AuthState {
  const Unauthenticated();
}

/// Login, registration, or verification failed with a readable message.
class AuthError extends AuthState {
  const AuthError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}