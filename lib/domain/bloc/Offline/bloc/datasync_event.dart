part of 'datasync_bloc.dart';

@immutable
abstract class DatasyncEvent {}
class DatasyncIntialEvent extends DatasyncEvent {
  final String villageName;

  DatasyncIntialEvent({required this.villageName});
 }

 class DataByCommunity extends DatasyncEvent {
  final String villageName;

  DataByCommunity({required this.villageName});
 }
class DatasyncDownloadBeneficiaryEvent extends DatasyncEvent {}