part of 'user_bloc.dart';

@immutable
abstract class UserState {}

class UserInitial extends UserState {}
class UserActionState extends UserState {}

class UserLoading extends UserState {}

class UserLoaded extends UserActionState {
  final List<User> users;
  UserLoaded(this.users);
}

class SingleUserLoaded extends UserState {
  final User user;
  SingleUserLoaded(this.user);
}

class UserError extends UserState {
  final String message;

  UserError({required this.message});
  
}