import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';


part 'verificationbeneficiary_event.dart';
part 'verificationbeneficiary_state.dart';

class VerificationbeneficiaryBloc extends Bloc<VerificationbeneficiaryEvent, VerificationbeneficiaryState> {
  VerificationbeneficiaryBloc() : super(VerificationbeneficiaryInitial()) {
    on<VerificationbeneficiaryEvent>(_verificationbeneficiaryEvent);
    
  }


  FutureOr<void> _verificationbeneficiaryEvent(VerificationbeneficiaryEvent event, Emitter<VerificationbeneficiaryState> emit) {
    
  }
}
