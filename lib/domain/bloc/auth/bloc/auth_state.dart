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

class AuthErrorState extends AuthActionState {
  final String message;

  AuthErrorState(this.message);
}
