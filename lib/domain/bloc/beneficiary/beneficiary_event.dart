part of 'beneficiary_bloc.dart';

@immutable
abstract class BeneficiaryEvent {}
final  class BeneficiaryInitialEvent  extends BeneficiaryEvent{}
final  class BeneficiaryCountEvent extends BeneficiaryEvent{}
class LoadBeneficiaryData extends BeneficiaryEvent {}
class LoadSingleBeneficiary extends BeneficiaryEvent {
  final String id;
  LoadSingleBeneficiary(this.id);
}
class SubmitBeneficiaryData extends BeneficiaryEvent {
  final List<String> bioData;
  final String geoLocation;
  final String imageData;
  final String phoneNumber;
  final int id;
  final String ninNumber;
  final String bodyStatus;
  final int houseHoldCount;
  final int householdAgeGroup;

  SubmitBeneficiaryData({
    required this.bioData,
    required this.geoLocation,
    required this.id,
    required this.imageData,
    required this.phoneNumber,
    required this.ninNumber,
    required this.bodyStatus,
    required this.houseHoldCount,
    required this.householdAgeGroup,
  });
}
class ClassGetBeneficiaryEvent extends BeneficiaryEvent{
  final String idNumber;

  ClassGetBeneficiaryEvent({required this.idNumber});
}

class VerifyFacialImageEvent extends BeneficiaryEvent {
  final int projectId;
  final String idNumber;
  final String capturedImageBase64;
  final String referenceImageBase64;

  VerifyFacialImageEvent({
    required this.projectId,
    required this.idNumber,
    required this.capturedImageBase64,
    required this.referenceImageBase64,
  });
}
final class MarkAttendanceEvent extends BeneficiaryEvent{
  final int projectId;
  final String idNumber;

  MarkAttendanceEvent({required this.projectId, required this.idNumber});
}
class LoadBeneficiariesFromDb extends BeneficiaryEvent {
  final List<Beneficiary> beneficiaries;

  LoadBeneficiariesFromDb(this.beneficiaries);
}
class LoadBeneficiaryOffline extends BeneficiaryEvent {
  final String idNumber;

  LoadBeneficiaryOffline(this.idNumber);
}





