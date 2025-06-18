class VillageResponse {
  final int count;
  final String villageName;

  VillageResponse({
    required this.count,
    required this.villageName,
  });

  factory VillageResponse.fromJson(Map<String, dynamic> json) {
    return VillageResponse(
      count: json['count'],
      villageName: json['villageName'],
    );
  }
}
