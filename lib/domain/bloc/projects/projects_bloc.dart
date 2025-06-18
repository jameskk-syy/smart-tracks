import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:nusuf/data/projects/project.dart';
import 'package:nusuf/domain/repositories/projects/projects.dart';
import 'package:nusuf/domain/responses/projects/project_response.dart';

part 'projects_event.dart';
part 'projects_state.dart';

class ProjectsBloc extends Bloc<ProjectsEvent, ProjectsState> {
  ProjectsBloc() : super(ProjectsInitial()) {
   on<FetchProjectsAndCount>(_loadProjectsData);

  }
  Future<void> _loadProjectsData(
  FetchProjectsAndCount event,
  Emitter<ProjectsState> emit,
) async {
  emit(ProjectsLoading());

  try {
    // Fetch both data sets
    final response = await ProjectsRepository.getProjectsByVillage(event.villageName);
    final countResponse = await ProjectsRepository.getProjectsCount(event.villageName);


    emit(ProjectsLoaded(
      projects: response,
      count: countResponse.projectCount ?? 0,
      villageName: countResponse.villageName ?? '',
  
    ));
  } catch (e) {
    emit(ProjectsError("Failed to load project data"));
  }
}

}

