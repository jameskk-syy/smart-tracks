import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:nusuf/domain/bloc/fingerprint/user.dart';
import 'package:nusuf/domain/bloc/fingerprint/userrepo.dart';

part 'user_event.dart';
part 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  UserBloc() : super(UserInitial()) {
    on<CreateUserEvent>(_createUserEvent);
    on<FetchAllUsersEvent>(_fetchAllUsersEvent);
    on<FetchUserByIdEvent>(_fetchUserByIdEvent);
  }

  FutureOr<void> _createUserEvent(CreateUserEvent event, Emitter<UserState> emit) async {
    emit(UserLoading());
    try {
      final repository = UserRepository();
      await repository.createUser(event.user);
      final users = await repository.getAllUsers();
      emit(UserLoaded(users));
    } catch (e) {
      emit(UserError(message: "Failed to create user: ${e.toString()}"));
    }
  }

  FutureOr<void> _fetchAllUsersEvent(FetchAllUsersEvent event, Emitter<UserState> emit) async {
    emit(UserLoading());
    try {
      final repository = UserRepository();
      final users = await repository.getAllUsers();
      emit(UserLoaded(users));
    } catch (e) {
      emit(UserError(message: "Failed to load users: ${e.toString()}"));
    }
  }

  FutureOr<void> _fetchUserByIdEvent(FetchUserByIdEvent event, Emitter<UserState> emit) async {
    emit(UserLoading());
    try {
      final repository = UserRepository();
      final user = await repository.getUserById(event.userId);
      if (user != null) {
        emit(SingleUserLoaded(user));
      } else {
        emit(UserError(message: "User not found"));
      }
    } catch (e) {
      emit(UserError(message: "Failed to fetch user: ${e.toString()}"));
    }
  }
}

