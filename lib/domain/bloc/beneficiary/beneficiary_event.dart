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


