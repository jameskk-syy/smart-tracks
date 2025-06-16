part of 'beneficiary_bloc.dart';

@immutable
abstract class BeneficiaryState {}

class BeneficiaryInitial extends BeneficiaryState {}
class BeneficiaryLoaded extends BeneficiaryState {
  final BeneficiaryResponse response;

  BeneficiaryLoaded({required this.response});
}

class BeneficialCountState extends BeneficiaryActionState {
  final VillageCount response;

  BeneficialCountState({required this.response});
}

class BeneficiaryLoading extends BeneficiaryState {}
class BeneficiaryError extends BeneficiaryState {
  final String message;

  BeneficiaryError(this.message);
}
class BeneficiaryActionState extends BeneficiaryState {
}
