part of 'projects_bloc.dart';

@immutable
abstract class ProjectsEvent {}

class FetchProjectsAndCount extends ProjectsEvent {
  final String villageName;

  FetchProjectsAndCount({required this.villageName});
}
class FetchOfflineProjects extends ProjectsEvent {
}
