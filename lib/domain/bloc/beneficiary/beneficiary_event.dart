part of 'beneficiary_bloc.dart';

@immutable
abstract class BeneficiaryEvent {}
final  class BeneficiaryInitialEvent  extends BeneficiaryEvent{}
final  class BeneficiaryCountEvent extends BeneficiaryEvent{}
class LoadBeneficiaryData extends BeneficiaryEvent {
  final String villageName;
  final  String  sort;
  final  int  size;
  final   int   page;

  LoadBeneficiaryData({required this.villageName, required this.sort, required  this.size, required this.page});
}
class LoadSingleBeneficiary extends BeneficiaryEvent {
  final String id;
  final  String userid;
  LoadSingleBeneficiary(this.id, this.userid);
}

class BeneficiaryVillages extends BeneficiaryEvent {
  final  String community;

  BeneficiaryVillages({required this.community});
  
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

class  BeneficiaryCreateEvent extends BeneficiaryEvent {
final String idNumber;
  final DateTime dateOfBirth;
  final String firstName;
  final String lastName;
  final String gender;
  final int age;
  final String bodyStatus;
  final String image;
  final int villageId;
  final bool isPrimary;
  final String county;
  final String subCounty;
  final String district;
  final String region;
  final String parish;  
  final String householdId;
  final String phoneNumber;
  final String geoLocation;
  final String ninNumber;
  final int houseHoldCount;
  final String householdAgeGroup;

   BeneficiaryCreateEvent({
    required this.idNumber,
    required this.dateOfBirth,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.age,
    required this.householdId,
    required this.bodyStatus,
    required this.isPrimary, 
    required this.county, 
    required this.subCounty, 
    required this.district, 
    required this.region, 
    required this.parish,
    required this.image,
    required this.villageId,
    required this.phoneNumber,
    required this.geoLocation,
    required this.ninNumber,
    required this.houseHoldCount,
    required this.householdAgeGroup,
  });
}





