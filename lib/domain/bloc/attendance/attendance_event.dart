part of 'attendance_bloc.dart';

@immutable
abstract class AttendanceEvents {}
final  class GetAllAtendance extends AttendanceEvents{
  final String villageName;

  GetAllAtendance(this.villageName);
}
final class MarkAttendanceEvent extends AttendanceEvents{
  final int projectId;
  final String idNumber;

  MarkAttendanceEvent({required this.projectId, required this.idNumber});
}
