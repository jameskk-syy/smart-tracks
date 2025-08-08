class VillageCount {
  final String message;
  final int? statusCode;
  final int entity; // ✅ Change this from Map to int

  VillageCount({
    required this.message,
    required this.entity,
    this.statusCode,
  });

  factory VillageCount.fromJson(Map<String, dynamic> json) {
    return VillageCount(
      message: json['message'] ?? '',
      entity: json['entity'] ?? 0,
      statusCode: json['statusCode'] ?? 500,
    );
  }
}
