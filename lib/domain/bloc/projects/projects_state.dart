part of 'projects_bloc.dart';

@immutable
abstract class ProjectsState {}

class ProjectsInitial extends ProjectsState {}
class ProjectsActionState extends ProjectsState{}

class ProjectsLoading extends ProjectsState {}
class ProjectsUpdateSuccess extends ProjectsActionState {}
class ProjectsUpdateFailure extends ProjectsActionState {
  final String message;

  ProjectsUpdateFailure(this.message);
}
class ProjectsLoaded extends ProjectsState {
  final int count;
  final String villageName;
  final List<Project> projects;

  ProjectsLoaded( {
    required this.count,
    required this.villageName,
    required this.projects,
  });

  @override
  List<Object?> get props => [count, villageName, projects];
}


class ProjectsError extends ProjectsState {
  final String message;

  ProjectsError(this.message);
}
