import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:http/http.dart';
import 'package:meta/meta.dart';
import 'package:nusuf/domain/repositories/beneficiaries.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/beneficiary_all.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/single_benifical.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/villagecountrespo.dart';

part 'beneficiary_event.dart';
part 'beneficiary_state.dart';

class BeneficiaryBloc extends Bloc<BeneficiaryEvent, BeneficiaryState> {
  BeneficiaryBloc() : super(BeneficiaryInitial()) {
    on<LoadBeneficiaryData>(_loadData);
     on<LoadSingleBeneficiary>(_loadSingle);
  }

  Future<void> _loadData(LoadBeneficiaryData event, Emitter<BeneficiaryState> emit) async {
    emit(BeneficiaryLoading());
    try {
      final response = await BeneficiaryRepository.getBeneficiaryByVillage("Bulindo");
      final count = await BeneficiaryRepository.getBeneficiaryCount("Makerere University");

      emit(BeneficiaryLoaded(response: response, count: count));
    } catch (e) {
      emit(BeneficiaryError("Failed to load beneficiary data"));
    }
  }
  Future<void> _loadSingle(LoadSingleBeneficiary event, Emitter<BeneficiaryState> emit) async {
  emit(BeneficiaryLoading());
  try {
    final response = await BeneficiaryRepository.getBeneficiaryById(event.id);
    emit(SingleBeneficiaryLoaded(response));
  } catch (e) {
    emit(BeneficiaryError("Failed to load single beneficiary"));
  }
}
}
