part of 'beneficiary_bloc.dart';

@immutable
abstract class BeneficiaryState {}

class BeneficiaryInitial extends BeneficiaryState {}
class BeneficiaryLoaded extends BeneficiaryState {
  final BeneficiaryResponse response;
  final int count;
  final  int  projectCount;

  BeneficiaryLoaded({
    required this.response,
    required this.count,
    required this.projectCount,
  });
}

class BeneficialCountState extends BeneficiaryActionState {
  final VillageCount response;

  BeneficialCountState({required this.response});
}

class BeneficiaryVillagesLoaded extends BeneficiaryState{
  final VillageResponses response;

  BeneficiaryVillagesLoaded({required this.response});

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
class SingleBeneficiaryLoadeds extends BeneficiaryActionState {
  final BeneficiarySingleResponse response;
  final  AlternateBeneficiaryResponse response2;

  SingleBeneficiaryLoadeds(this.response, this.response2);
}
class BeneficiarySubmissionSuccess extends BeneficiaryActionState {}

class BeneficiarySubmissionFailure extends BeneficiaryActionState {
  final String message;

  BeneficiarySubmissionFailure(this.message);
}
class VerifyFacialImageSuccessState extends BeneficiaryActionState {
  final String message;
  VerifyFacialImageSuccessState({required this.message});
}

class VerifyFacialImageFailedState extends BeneficiaryActionState {}
class MarkFacialImageFailedState extends BeneficiaryActionState {}
class BeneficiaryCreate  extends BeneficiaryActionState {
  final String message;

  BeneficiaryCreate({required this.message});

}
class BeneficiaryAdderror extends BeneficiaryActionState {
  final String message;

  BeneficiaryAdderror({required this.message});

}

