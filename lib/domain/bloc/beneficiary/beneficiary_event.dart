part of 'beneficiary_bloc.dart';

@immutable
abstract class BeneficiaryEvent {}
final  class BeneficiaryInitialEvent  extends BeneficiaryEvent{}
final  class BeneficiaryCountEvent extends BeneficiaryEvent{}
