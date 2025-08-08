import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:nusuf/Core/Helper/db_helper.dart';
import 'package:nusuf/data/beneficiaries/beneficiary.dart';
import 'package:nusuf/data/projects/project.dart';
import 'package:nusuf/domain/repositories/projects/projects.dart';
import 'package:nusuf/domain/responses/projects/project_response.dart';

part 'projects_event.dart';
part 'projects_state.dart';

class ProjectsBloc extends Bloc<ProjectsEvent, ProjectsState> {
  ProjectsBloc() : super(ProjectsInitial()) {
    on<FetchProjectsAndCount>(_loadProjectsData);
     on<UploadProjectImageEvent>(uploadProjectImageEvent);
    on<FetchOfflineProjects>((event, emit) async {
      final DbHelper dbHelper = DbHelper();
      final localProjects = await dbHelper.getAllProjects();
      emit(ProjectsLoading());
      try {
        emit(
          ProjectsLoaded(
            count: localProjects.length,
            villageName: "",
            projects: localProjects,
          ),
        );
      } catch (e) {
        emit(ProjectsError("Failed to load offline data: $e"));
      }
    });
  }
}
Future<void> uploadProjectImageEvent(UploadProjectImageEvent event, Emitter<ProjectsState> emit) async {
  print("Uploading image for project: ${event.projectId} - ${event.base64Image.length} characters");
  emit(ProjectsLoading());

  try {
    final response = await ProjectsRepository.uploadProjectImage(
      event.projectId,
      event.base64Image,
    );

    final statusCode = response['statusCode'];
    final body = response['body'];
    final message = body['message'];

    print("Upload response: $body");

    if (statusCode == 200 && message == "Images uploaded successfully") {
      emit(ProjectsUpdateSuccess());
    } else {
      emit(ProjectsUpdateFailure(message ?? "Failed to upload image"));
    }
  } catch (error) {
    print("Failed to upload image: $error");
    emit(ProjectsUpdateFailure("Something went wrong"));
  }
}
Future<void> _loadProjectsData(
  FetchProjectsAndCount event,
  Emitter<ProjectsState> emit,
) async {
  emit(ProjectsLoading());

  try {
    // Fetch both data sets
    final response = await ProjectsRepository.getProjectsByVillage(
      event.userId.toString(),
    );
    final countResponse = await ProjectsRepository.getProjectsCount(
      event.villageName,
    );

    final count =  response.length;

    emit(
      ProjectsLoaded(
        projects: response,
        count: countResponse.projectCount ?? 0,
        villageName: countResponse.villageName ?? '',
      ),
    );
  } catch (e) {
    emit(ProjectsError("Failed to load project data"));
  }
}
