
abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  AuthAuthenticated();
}


class AuthUnauthenticated extends AuthState {}

class OtpSent extends AuthState {}

class OtpVerified extends AuthState {
  final bool isRegistered;
  OtpVerified({required this.isRegistered});
}

class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}