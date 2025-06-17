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

