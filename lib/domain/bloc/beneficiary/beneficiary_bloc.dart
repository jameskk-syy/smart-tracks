import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:http/http.dart';
import 'package:meta/meta.dart';
import 'package:nusuf/Core/Helper/db_helper.dart';
import 'package:nusuf/data/beneficiaries/beneficiary.dart';
import 'package:nusuf/data/beneficiaries/beneficiarydata.dart';
import 'package:nusuf/domain/repositories/Attendance/attendance.dart';
import 'package:nusuf/domain/repositories/Beneficiary/beneficiaries.dart';
import 'package:nusuf/domain/repositories/verification/verification.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/beneficiary_all.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/single_benifical.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/villagecountrespo.dart';

part 'beneficiary_event.dart';
part 'beneficiary_state.dart';

class BeneficiaryBloc extends Bloc<BeneficiaryEvent, BeneficiaryState> {
  BeneficiaryBloc() : super(BeneficiaryInitial()) {
    on<LoadBeneficiaryData>(_loadData);
    on<LoadSingleBeneficiary>(_loadSingle);
    on<SubmitBeneficiaryData>(_submitBeneficiaryData);
    on<ClassGetBeneficiaryEvent>(_classGetBeneficiaryEvent);
    on<VerifyFacialImageEvent>(_verifyFacialImageEvent);
    on<MarkAttendanceEvent>(_markAttendanceEvent);
    on<LoadBeneficiariesFromDb>((event, emit) {
  emit(BeneficiaryLoaded(
    response: BeneficiaryResponse(
      message: 'Loaded from local database',
      entity: event.beneficiaries,
      statusCode: 200,
    ),
    count: VillageCount(
      message: 'Local count',
      entity: event.beneficiaries.length,
      statusCode: 200,
    ),
  ));
});

on<LoadBeneficiaryOffline>((event, emit) async {
  try {
    final local = await DbHelper().getBeneficiaryByIdNumber(event.idNumber);
    if (local != null) {
      final entity = BeneficiaryEntity(
        id: local.id,
        firstName: local.firstName,
        lastName: local.lastName,
        idNumber: local.idNumber,
        phoneNumber: local.phoneNumber,
        gender: local.gender,
        age: local.age,
        dateOfBirth: null,
        image: local.image,
        bodyStatus: local.bodyStatus,
        district: local.district,
        county: local.county,
        subCounty: local.subCounty,
        parish: local.parish,
        village: local.village,
        region: local.region,
        location: "${local.parish}, ${local.village}",
        ninNumber: null,
        householdCount: local.noOfHouseHoldMembers,
        householdAgeGroup: local.ageGroup?.toString() ?? "-",
      );

      emit(SingleBeneficiaryLoaded(
        BeneficiarySingleResponse(
          message: "Loaded from local DB",
          entity: entity,
          statusCode: 200,
        ),
      ));
    } else {
      emit(BeneficiaryError("Beneficiary not found locally."));
    }
  } catch (e) {
    emit(BeneficiaryError("Local fetch error: $e"));
  }
});


  }

  Future<void> _loadData(
    LoadBeneficiaryData event,
    Emitter<BeneficiaryState> emit,
  ) async {
    emit(BeneficiaryLoading());
    try {
      final response = await BeneficiaryRepository.getBeneficiaryByVillage(
        "Bulindo",
      );
      final count = await BeneficiaryRepository.getBeneficiaryCount(
        "Makerere University",
      );

      emit(BeneficiaryLoaded(response: response, count: count));
    } catch (e) {
      emit(BeneficiaryError("Failed to load beneficiary data"));
    }
  }

  Future<void> _loadSingle(
    LoadSingleBeneficiary event,
    Emitter<BeneficiaryState> emit,
  ) async {
    emit(BeneficiaryLoading());
    try {
      BeneficiarySingleResponse response = await BeneficiaryRepository.getBeneficiaryById(event.id);
        emit(SingleBeneficiaryLoaded(response));
       
    } catch (e) {
      emit(BeneficiaryError("Failed to load single beneficiary"));
    }
  }

  Future<void> _submitBeneficiaryData(
    SubmitBeneficiaryData event,
    Emitter<BeneficiaryState> emit,
  ) async {
    emit(BeneficiaryLoading());
    try {
      await BeneficiaryRepository.submitBeneficiaryData(
        bioData: event.bioData,
        geoLocation: event.geoLocation,
        imageData: event.imageData,
        phoneNumber: event.phoneNumber,
        ninNumber: event.ninNumber,
        id: event.id,
        bodyStatus: event.bodyStatus,
        houseHoldCount: event.houseHoldCount,
        householdAgeGroup: event.householdAgeGroup,
      );
      emit(BeneficiarySubmissionSuccess());
    } catch (e) {
      emit(BeneficiarySubmissionFailure("Failed to submit beneficiary data"));
    }
  }
  FutureOr<void> _classGetBeneficiaryEvent(ClassGetBeneficiaryEvent event, Emitter<BeneficiaryState> emit) async{
     emit(BeneficiaryLoading());
    try {
     BeneficiarySingleResponse  response = await BeneficiaryRepository.getBeneficiaryById(event.idNumber);
      emit(SingleBeneficiaryLoaded(response));
    } catch (e) {
      emit(BeneficiarySubmissionFailure("Failed to load beneficiary data"));
    }
  }

  FutureOr<void> _verifyFacialImageEvent(VerifyFacialImageEvent event, Emitter<BeneficiaryState> emit) async{
    emit(BeneficiaryLoading());

    print(event.capturedImageBase64);
    print(event.referenceImageBase64);
    try {
      final  response  =  await VerificationFacial.verifyFace(event.capturedImageBase64, event.referenceImageBase64);
      if(response.similarity >= 0.3){
        emit(VerifyFacialImageSuccessState());
      }
      else{
       emit(VerifyFacialImageFailedState());  
      }

    } catch (e) {
      emit(BeneficiaryError("Failed to verify facial image"));
    }
  }

  FutureOr<void> _markAttendanceEvent(MarkAttendanceEvent event, Emitter<BeneficiaryState> emit) async {
    emit(BeneficiaryLoading());
    try {
      final  response  = await AttendanceRepositorys.markAttendance(projectId: event.projectId, idNumber: event.idNumber);
      emit(VerifyFacialImageSuccessState());
      print('${response.statusCode} ${response.message.toString()}');
    } catch (e) {
      emit(BeneficiaryError("Failed to mark attendance"));
    }
  }
}
