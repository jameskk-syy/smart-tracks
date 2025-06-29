part of 'beneficiary_bloc.dart';

@immutable
abstract class BeneficiaryState {}

class BeneficiaryInitial extends BeneficiaryState {}
class BeneficiaryLoaded extends BeneficiaryState {
  final BeneficiaryResponse response;
  final VillageCount count;

  BeneficiaryLoaded({
    required this.response,
    required this.count,
  });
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
class SingleBeneficiaryLoaded extends BeneficiaryActionState {
  final BeneficiarySingleResponse response;

  SingleBeneficiaryLoaded(this.response);
}
class BeneficiarySubmissionSuccess extends BeneficiaryActionState {}

class BeneficiarySubmissionFailure extends BeneficiaryActionState {
  final String message;

  BeneficiarySubmissionFailure(this.message);
}
class VerifyFacialImageSuccessState extends BeneficiaryActionState {}

class VerifyFacialImageFailedState extends BeneficiaryActionState {}
class MarkFacialImageFailedState extends BeneficiaryActionState {}

