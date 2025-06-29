part of 'datasync_bloc.dart';

@immutable
abstract class DatasyncEvent {}
class DatasyncIntialEvent extends DatasyncEvent {}
class DatasyncDownloadBeneficiaryEvent extends DatasyncEvent {}
