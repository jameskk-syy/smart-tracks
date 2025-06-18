part of 'attendance_bloc.dart';

@immutable
abstract class AttendanceStates {}

class AttendanceInitial extends AttendanceStates {}
class AttendanceActionState extends AttendanceStates{}
class AttendanceLoadingState extends AttendanceStates{}
class AttendanceLoadedState extends AttendanceStates{
  final  AttendanceResponses response;

  AttendanceLoadedState({required this.response});
}
class AttendanceErrorState  extends AttendanceStates{
  final String error;

  AttendanceErrorState({required this.error});
}


