class FaceVerificationResponse {
  final double distance;
  final String metric;
  final String model;
  final double seconds;
  final bool success;
  final String trxId;
  final bool verified;

  FaceVerificationResponse({
    required this.distance,
    required this.metric,
    required this.model,
    required this.seconds,
    required this.success,
    required this.trxId,
    required this.verified,
  });

  factory FaceVerificationResponse.fromJson(Map<String, dynamic> json) {
    return FaceVerificationResponse(
      distance: (json['distance'] as num).toDouble(),
      metric: json['metric'],
      model: json['model'],
      seconds: (json['seconds'] as num).toDouble(),
      success: json['success'],
      trxId: json['trx_id'],
      verified: json['verified'],
    );
  }
}
