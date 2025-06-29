part of 'user_bloc.dart';

@immutable
abstract class UserEvent {}
class CreateUserEvent extends UserEvent {
  final User user;
  CreateUserEvent(this.user);
}

class FetchAllUsersEvent extends UserEvent {}

class FetchUserByIdEvent extends UserEvent {
  final String userId;
  FetchUserByIdEvent(this.userId);
}
