import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:meta/meta.dart';
import 'package:nusuf/Core/Helper/db_helper.dart';
import 'package:nusuf/data/beneficiaries/beneficiary.dart';
import 'package:nusuf/data/beneficiaries/beneficiarydata.dart';
import 'package:nusuf/domain/repositories/Attendance/attendance.dart';
import 'package:nusuf/domain/repositories/Beneficiary/beneficiaries.dart';
import 'package:nusuf/domain/repositories/verification/verification.dart';
import 'package:nusuf/domain/responses/Otpresponse/village_response.dart';
import 'package:nusuf/domain/responses/alternativebeneficiaries.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/beneficiary_all.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/single_benifical.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/villagecountrespo.dart';
import 'package:nusuf/domain/responses/projects/project_count.dart';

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
    on<BeneficiaryCreateEvent>(_beneficiaryCreateEvent);
    on<BeneficiaryVillages>(_beneficiaryVillages);
    on<LoadBeneficiariesFromDb>((event, emit) {
      // emit(
      //   BeneficiaryLoaded(
      //     response: BeneficiaryResponse(
      //       message: 'Loaded from local database',
      //       beneficiaries: event.beneficiaries,
      //       statusCode: 200, 
      //       page: null,
      //     ),
      //     count: event.beneficiaries.length,
      //     projectCount: 0,
      //   ),
      // );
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
          print("Local Beneficiary: ${entity.image} ${entity.lastName}");
          emit(
            SingleBeneficiaryLoaded(
              BeneficiarySingleResponse(
                message: "Loaded from local DB",
                entity: entity,
                statusCode: 200,
              ),
            ),
          );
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
        event.villageName,event.page,event.size,event.sort
      );
      final count = await BeneficiaryRepository.getBeneficiaryCount(
        event.villageName,
      );
      final projectcount = await BeneficiaryRepository.getProjectCount(
        event.villageName,
      );
      emit(
        BeneficiaryLoaded(
          response: response,
          count: response.page.totalElements,
          projectCount: projectcount.entity,
        ),
      );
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
      print("userid ${event.userid} ${event.id}");
      BeneficiarySingleResponse response =
          await BeneficiaryRepository.getBeneficiaryById(event.id);
      AlternateBeneficiaryResponse altResponse =
          await BeneficiaryRepository.getAlternateBeneficiaries(event.userid);
      print("altResponse ${altResponse.entity.length}");
      emit(SingleBeneficiaryLoadeds(response,altResponse));
    } catch (e) {
      emit(BeneficiaryError("Failed to load single beneficiary"));
    }
  }

  Future<void> _submitBeneficiaryData(
    SubmitBeneficiaryData event,
    Emitter<BeneficiaryState> emit,
  ) async {
    emit(BeneficiaryLoading());
    print("Submitting data for ID: ${event.ninNumber}  ${event.id}");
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

  FutureOr<void> _classGetBeneficiaryEvent(
    ClassGetBeneficiaryEvent event,
    Emitter<BeneficiaryState> emit,
  ) async {
    emit(BeneficiaryLoading());
    try {
      BeneficiarySingleResponse response =
          await BeneficiaryRepository.getBeneficiaryById(event.idNumber);
      emit(SingleBeneficiaryLoaded(response));
    } catch (e) {
      emit(BeneficiarySubmissionFailure("Failed to load beneficiary data"));
    }
  }

  FutureOr<void> _verifyFacialImageEvent(
    VerifyFacialImageEvent event,
    Emitter<BeneficiaryState> emit,
  ) async {
    emit(BeneficiaryLoading());
    try {
      final response = await VerificationFacial.verifyFace(
        event.capturedImageBase64,
        event.referenceImageBase64,
      );
      if (response.similarity >= 0.3) {
        emit(VerifyFacialImageSuccessState(message: ""));
      } else {
        emit(VerifyFacialImageFailedState());
      }
    } catch (e) {
      emit(BeneficiaryError("Failed to verify facial image"));
    }
  }

  FutureOr<void> _markAttendanceEvent(
    MarkAttendanceEvent event,
    Emitter<BeneficiaryState> emit,
  ) async {
    emit(BeneficiaryLoading());
    try {
      final response = await AttendanceRepositorys.markAttendance(
        projectId: event.projectId,
        idNumber: event.idNumber,
      );
      emit(VerifyFacialImageSuccessState(message: response.message));
    } catch (e) {
      debugPrint('Attendance error: $e');
      final cleanMessage = e.toString().replaceAll(RegExp(r'Exception:\s*'), '').replaceAll('Error marking attendance: ', '');
      emit(BeneficiaryError(cleanMessage));
    }
  }

  Future<void> _beneficiaryVillages(
    BeneficiaryVillages event,
    Emitter<BeneficiaryState> emit,
  ) async {
    emit(BeneficiaryLoading());
    try {
      final response = await BeneficiaryRepository.getBeneficiaryVillages(
        event.community,
      );
      emit(BeneficiaryVillagesLoaded(response: response));
    } catch (e) {
      emit(BeneficiaryError("Failed to load beneficiary villages"));
    }
  }

  FutureOr<void> _beneficiaryCreateEvent(
    BeneficiaryCreateEvent event,
    Emitter<BeneficiaryState> emit,
  ) async {
    emit(BeneficiaryLoading());
    try {
      final response = await BeneficiaryRepository.createBeneficiary(
        idNumber: event.idNumber,
        dateOfBirth: event.dateOfBirth,
        firstName: event.firstName,
        lastName: event.lastName,
        gender: event.gender,
        age: event.age,
        bodyStatus: event.bodyStatus,
        image: event.image,
        villageId: event.villageId,
        phoneNumber: event.phoneNumber,
        geoLocation: event.geoLocation,
        isPrimary: event.isPrimary,
        county: event.county,
        subCounty: event.subCounty,
        district: event.district,
        householdId: event.householdId,
        region: event.region,
        parish: event.parish,
        ninNumber: event.ninNumber,
        houseHoldCount: event.houseHoldCount,
        householdAgeGroup: event.householdAgeGroup,
      );

      emit(BeneficiaryCreate(message: 'Beneficiary created successfully'));
    } catch (e) {
      final cleanMessage = e.toString().replaceAll(RegExp(r'Exception:\s*'), '').replaceAll('Error marking attendance: ', '');
      emit(BeneficiaryAdderror(message:cleanMessage));
    }
  }
}
