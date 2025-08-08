part of 'auth_bloc.dart';

@immutable
abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthActionState extends AuthState {}

class AuthLoadingState extends AuthState {}

class AuthSuccessState extends AuthActionState {
  final String role;

  AuthSuccessState({required this.role});
}

class AuthResetSuccessState extends AuthActionState {
  final String message;

  AuthResetSuccessState({required this.message});
}


class AuthOtpVerification extends AuthActionState {
  final String message;

  AuthOtpVerification({required this.message});
}

class AuthErrorState extends AuthActionState {
  final String message;

  AuthErrorState(this.message);
}

class AuthLoggedOutState extends AuthActionState {
}

