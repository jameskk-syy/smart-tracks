part of 'auth_bloc.dart';

@immutable
abstract class AuthEvent {}
class AuthLoginEvent extends AuthEvent{
  final String  identifier;
  final String password;

  AuthLoginEvent({required this.identifier, required this.password});
}

class AuthVerifyOtpEvent extends AuthEvent{
  final String otp;

  AuthVerifyOtpEvent({required this.otp});
}
class  AuthResetPassword extends AuthEvent{
    final String previousPassword;
    final String email;
    final String password;

    AuthResetPassword({
      required this.previousPassword,
      required this.email,
      required this.password,
    });
}
class AuthLogoutEvent extends AuthEvent {
}

