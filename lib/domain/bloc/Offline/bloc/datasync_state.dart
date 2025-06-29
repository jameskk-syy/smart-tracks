part of 'datasync_bloc.dart';

@immutable
abstract class DatasyncState {}

class DatasyncInitial extends DatasyncState {}
class DatasyncActionState  extends DatasyncState{}
class DataLoadedState extends  DatasyncState{
  final  BeneficiaryResponse response;
  final List<Project> responses;

  DataLoadedState({required this.response, required this.responses});

}
class DataSyncLoadingState extends DatasyncState{

}
class DataSyncErrorState extends DatasyncActionState{
  final String error;

  DataSyncErrorState({required this.error});
}
