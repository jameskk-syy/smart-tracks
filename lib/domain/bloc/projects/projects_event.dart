part of 'projects_bloc.dart';

@immutable
abstract class ProjectsEvent {}

class FetchProjectsAndCount extends ProjectsEvent {
  final String villageName;
  final  int projectId;
  final  int userId;

  FetchProjectsAndCount({required this.villageName, required this.projectId ,  required this.userId});
}
class FetchOfflineProjects extends ProjectsEvent {
}
class UploadProjectImageEvent extends ProjectsEvent {
  final String projectId;
  final String base64Image;

  UploadProjectImageEvent({
    required this.projectId,
    required this.base64Image,
  });
}
