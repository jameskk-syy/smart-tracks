import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:nusuf/domain/repositories/auth/auth.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(AuthInitial()) {
    // Handle login event
    on<AuthLoginEvent>(_authLoginEvent);
  }

  FutureOr<void> _authLoginEvent(AuthLoginEvent event, Emitter<AuthState> emit) async {
  emit(AuthLoadingState());
  print(event.username);
  try {
    final response = await AuthRepositorys.login(event.username, event.password);
    
    // Navigate only after saving data is 
    print(response.entity.roles.first.name);
    
    emit(AuthSuccessState(role:response.entity.roles.first.name));
  } catch (e) {
    emit(AuthErrorState("Login failed"));
  }
}

}

