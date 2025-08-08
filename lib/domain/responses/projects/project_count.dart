class VillageResponse {
  final String? villageName;
  final int? totalBudget;
  final int? projectCount;

  VillageResponse({
    this.villageName,
    this.totalBudget,
    this.projectCount,
  });

  factory VillageResponse.fromJson(Map<String, dynamic> json) {
    return VillageResponse(
      villageName: json['villageName'] as String?,
      totalBudget: json['totalBudget'] as int?,
      projectCount: json['projectCount'] as int?,
    );
  }
}

class VillageStatsResponse {
  final String? message;
  final int? statusCode;
  final List<VillageResponse>? entity;

  VillageStatsResponse({
    this.message,
    this.statusCode,
    this.entity,
  });

  factory VillageStatsResponse.fromJson(Map<String, dynamic> json) {
    return VillageStatsResponse(
      message: json['message'] as String?,
      statusCode: json['statusCode'] as int?,
      entity: (json['entity'] as List?)
          ?.map((e) => VillageResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
