import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc(this._authRepository) : super(AuthInitial()) {
    on<CheckAuthStatusEvent>(_onCheckAuthStatus);
    on<SendOtpEvent>(_onSendOtp);
    on<VerifyOtpEvent>(_onVerifyOtp);
    on<LogoutEvent>(_onLogout);
  }

  // AuthBloc.dart
Future<void> _onCheckAuthStatus(CheckAuthStatusEvent event, Emitter<AuthState> emit) async {
  emit(AuthLoading());
  try {
    final isLoggedIn = await _authRepository.isLoggedIn();
    if (isLoggedIn) {
      emit(AuthAuthenticated()); // ✅ no user needed
    } else {
      emit(AuthUnauthenticated());
    }
  } catch (e) {
    emit(AuthError(e.toString()));
  }
}



  Future<void> _onSendOtp(SendOtpEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await _authRepository.sendOtp(event.mobile);
      emit(OtpSent());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

 Future<void> _onVerifyOtp(VerifyOtpEvent event, Emitter<AuthState> emit) async {
  emit(AuthLoading());
  try {
    final response = await _authRepository.verifyOtp(event.mobile, event.otp);
    if (response['is_registered'] == false) {
      emit(OtpVerified(isRegistered: false));
    } else {
      emit(AuthAuthenticated()); // ✅ directly authenticated
    }
  } catch (e) {
    emit(AuthError(e.toString()));
  }
}


  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await _authRepository.logout();
      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}