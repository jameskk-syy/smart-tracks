import 'package:nusuf/data/projects/project.dart';

class ProjectResponse {
  final List<Project> entity;
  final String message;
  final int statusCode;

  ProjectResponse({
    required this.entity,
    required this.message,
    required this.statusCode,
  });

  factory ProjectResponse.fromJson(Map<String, dynamic> json) {
    return ProjectResponse(
      entity: (json['entity'] as List<dynamic>)
          .map((e) => Project.fromJson(e))
          .toList(),
      message: json['message'],
      statusCode: json['statusCode'],
    );
  }
}
