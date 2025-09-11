import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:meta/meta.dart';
import 'package:nusuf/domain/repositories/auth/auth.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthInitial()) {
    // Handle login event
    on<AuthLoginEvent>(_authLoginEvent);
    on<AuthVerifyOtpEvent>(_authVerifyOtp);
    on<AuthResetPassword>(_authResetPassword);
    on<AuthLogoutEvent>(_authLogoutEvent);

  }

  FutureOr<void> _authLoginEvent(
    AuthLoginEvent event,
    Emitter<AuthState> emit,
  ) async {
    String error = "";
    emit(AuthLoadingState());

    try {
      final response = await AuthRepositorys.login(
        event.identifier,
        event.password,
      );
      if (response.statusCode == 200) {
        emit(AuthSuccessState(role: response.entity.roles.first.name));
      } else if (response.statusCode == 401) {
        error = response.message;
        emit(AuthErrorState(response.message));
      } else if (response.statusCode == 403) {
        error = response.message;
        emit(AuthErrorState(response.message));
      }
    } catch (e) {
      debugPrint('login error: $e');
      final cleanMessage = e.toString().replaceAll(RegExp(r'Exception:\s*'), '').replaceAll('Error marking attendance: ', '');
      emit(AuthErrorState(cleanMessage));
    }
  }

  FutureOr<void> _authVerifyOtp(
    AuthVerifyOtpEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoadingState());
    try {
      final response = await AuthRepositorys.verifyOtp(event.otp);
      emit(AuthOtpVerification(message: response.message));
    } catch (e) {
      debugPrint('login error: $e');
      final cleanMessage = e.toString().replaceAll(RegExp(r'Exception:\s*'), '').replaceAll('Error marking attendance: ', '');
      emit(AuthErrorState(cleanMessage));
    }
  }

  FutureOr<void> _authResetPassword(AuthResetPassword event, Emitter<AuthState> emit) async{
    emit(AuthLoadingState());
    try {
      final response = await AuthRepositorys.resetFirstTimePassword(event.previousPassword, event.email, event.password);
      emit(AuthResetSuccessState(message: response.message));
    } catch (e) {
     debugPrint('login error: $e');
      final cleanMessage = e.toString().replaceAll(RegExp(r'Exception:\s*'), '').replaceAll('Error marking attendance: ', '');
      emit(AuthErrorState(cleanMessage));
    }
  }

  FutureOr<void> _authLogoutEvent(AuthLogoutEvent event, Emitter<AuthState> emit) async{
      emit(AuthLoadingState());
    try {
      final response = await AuthRepositorys.logoutEvent();
      emit(AuthLoggedOutState());
    } catch (e) {
      emit(AuthErrorState("reset password failed"));
    }
  }
}
