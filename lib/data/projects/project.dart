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
    id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
    projectName: json['projectName']?.toString() ?? "",
    projectDescription: json['projectDescription']?.toString() ?? "NA",
    startDate: json['startDate']?.toString() ?? '',
    endDate: json['endDate']?.toString() ?? '',
    villageName: json['villageName']?.toString() ?? '',
    dailyRate: (json['dailyRate'] is num)
        ? (json['dailyRate'] as num).toDouble()
        : double.tryParse(json['dailyRate'].toString()) ?? 0.0,
    projectId: json['projectId']?.toString() ?? '',
    budget: (json['budget'] is num)
        ? (json['budget'] as num).toDouble()
        : double.tryParse(json['budget'].toString()) ?? 0.0,
    beneficiaryIds: (json['beneficiaryIds'] as List<dynamic>?)
            ?.map((e) => e is int ? e : int.tryParse(e.toString()) ?? 0)
            .toList() ??
        [],
    beneficiaryCount: json['beneficiaryCount'] is int
        ? json['beneficiaryCount']
        : int.tryParse(json['beneficiaryCount'].toString()) ?? 0,
    beneficiaries: (json['beneficiaries'] as List<dynamic>?)
            ?.map((e) => Beneficiary.fromJson(e))
            .toList() ??
        [],
  );
}
}
