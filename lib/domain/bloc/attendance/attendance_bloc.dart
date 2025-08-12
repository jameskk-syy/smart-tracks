import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:nusuf/domain/repositories/Attendance/attendance.dart';
import 'package:nusuf/domain/responses/attendance/attendenance.dart';
import 'package:nusuf/ui/pages/attendance/id_identification.dart';

part 'attendance_event.dart';
part 'attendance_state.dart';

class AttendanceBlocs extends Bloc<AttendanceEvents, AttendanceStates> {
  AttendanceBlocs() : super(AttendanceInitial()) {
    on<AttendanceEvents>(attendanceEvents);
    on<GetAllAtendance>(getAllAtendance);
    on<MarkAttendanceEvent>(markAttendance);
  }
 
  

  FutureOr<void> attendanceEvents(AttendanceEvents event, Emitter<AttendanceStates> emit) {

  }

  FutureOr<void> getAllAtendance(GetAllAtendance event, Emitter<AttendanceStates> emit) async{
    emit(AttendanceLoadingState());
    try {
      final  response =  await  AttendanceRepositorys.getAttedanceByProjectId(event.villageName);
      print("response attendance  list: ${response.entity?.first.idNumber}");
      emit(AttendanceLoadedState(response: response));
    } catch (e) {
      emit(AttendanceErrorState(error: "failed to  fetch  attendance records"));
    }

  }
  FutureOr<void> markAttendance(MarkAttendanceEvent event, Emitter<AttendanceStates> emit) async {
    emit(AttendanceLoadingState());
    try {
      final  response  = await AttendanceRepositorys.markAttendance(projectId: event.projectId, idNumber: event.idNumber);
    } catch (e) {
      // emit(AttendanceErrorState(error: "Already attendance marked"));
      final cleanMessage = e.toString().replaceAll(RegExp(r'Exception:\s*'), '').replaceAll('Error marking attendance: ', '');
      emit(AttendanceErrorState(error:cleanMessage));
    }
  }
}
