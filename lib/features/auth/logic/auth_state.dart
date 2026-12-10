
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
  const AuthOtpRequired({required this.email, this.pendingUser});

  final String email;
  final UserModel? pendingUser;

  @override
  List<Object?> get props => [email, pendingUser];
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