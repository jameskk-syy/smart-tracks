class ApiResponse {
  final int statusCode;
  final String message;
  final dynamic entity;

  ApiResponse({
    required this.statusCode,
    required this.message,
    this.entity,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse(
      statusCode: json['statusCode'] ?? 0,
      message: json['message'] ?? '',
      entity: json['entity'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'statusCode': statusCode,
      'message': message,
      'entity': entity,
    };
  }
}
