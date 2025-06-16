import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:http/http.dart';
import 'package:meta/meta.dart';
import 'package:nusuf/domain/repositories/beneficiaries.dart';
import 'package:nusuf/domain/responses/beneficiary_all.dart';

part 'beneficiary_event.dart';
part 'beneficiary_state.dart';

class BeneficiaryBloc extends Bloc<BeneficiaryEvent, BeneficiaryState> {
  BeneficiaryBloc() : super(BeneficiaryInitial()) {
    on<BeneficiaryInitialEvent>(beneficiaryInitialEvent);
  }

 Future<void> beneficiaryInitialEvent(BeneficiaryInitialEvent event, Emitter<BeneficiaryState> emit) async {
  emit(BeneficiaryLoading());
  try {
    BeneficiaryResponse response = await BeneficiaryRepository.getBeneficiaryByVillage("Makerere University");

    emit(BeneficiaryLoaded(response: response));
  } catch (e) {
    emit(BeneficiaryError('Failed to load beneficiary data'));
  }
}

}
