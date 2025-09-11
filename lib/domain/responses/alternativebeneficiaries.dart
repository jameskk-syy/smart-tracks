class AlternateBeneficiaryResponse {
  final String message;
  final int statusCode;
  final List<dynamic> entity; // Keep as list for consistency

  AlternateBeneficiaryResponse({
    required this.message,
    required this.statusCode,
    required this.entity,
  });

  factory AlternateBeneficiaryResponse.fromJson(Map<String, dynamic> json) {
    // If entity is not a list, return an empty list
    final entityData = json['entity'];
    List<dynamic> parsedEntity = [];

    if (entityData is List) {
      parsedEntity = entityData;
    } else if (entityData == null) {
      parsedEntity = [];
    } else {
      // if it's a number or single object, wrap it in a list
      parsedEntity = [entityData];
    }

    return AlternateBeneficiaryResponse(
      message: json['message'] ?? '',
      statusCode: json['statusCode'] ?? 0,
      entity: parsedEntity,
    );
  }
}
