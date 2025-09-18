abstract class AuthEvent {}

class CheckAuthStatusEvent extends AuthEvent {}

class SendOtpEvent extends AuthEvent {
  final String mobile;
  SendOtpEvent(this.mobile);
}

class VerifyOtpEvent extends AuthEvent {
  final String mobile;
  final String otp;
  VerifyOtpEvent(this.mobile, this.otp);
}

class LogoutEvent extends AuthEvent {}