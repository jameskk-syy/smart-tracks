import 'package:nusuf/data/beneficiaries/beneficiary.dart';

class Project {
  final int id;
  final String projectName;
  final String? projectDescription;
  final String startDate;
  final String endDate;
  final String? projectId;
  final String villageName;
  final double dailyRate;
  final double budget;
  final List<int> beneficiaryIds;
  final int beneficiaryCount;
  final List<Beneficiary> beneficiaries;

  Project({
    required this.id,
    required this.projectName,
    this.projectDescription,
    required this.startDate,
    this.projectId,
    required this.endDate,
    required this.villageName,
    required this.dailyRate,
    required this.budget,
    required this.beneficiaryIds,
    required this.beneficiaryCount,
    required this.beneficiaries,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'],
      projectName: json['projectName'],
      projectDescription: json['projectDescription'] ?? "NA",
      startDate: json['startDate'],
      endDate: json['endDate'],
      villageName: json['villageName'],
      dailyRate: json['dailyRate'],
      projectId: json['projectId'],
      budget: json['budget'],
      beneficiaryIds: List<int>.from(json['beneficiaryIds'] ?? []),
      beneficiaryCount: json['beneficiaryCount'],
      beneficiaries: (json['beneficiaries'] as List<dynamic>?)
              ?.map((e) => Beneficiary.fromJson(e))
              .toList() ??
          [],
    );
  }
}
