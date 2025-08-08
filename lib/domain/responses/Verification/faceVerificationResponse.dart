class FaceVerificationResponse {
  final double similarity;
  final bool match;

  FaceVerificationResponse({
    required this.similarity,
    required this.match,
  });

  factory FaceVerificationResponse.fromJson(Map<String, dynamic> json) {
    return FaceVerificationResponse(
      similarity: (json['similarity'] as num).toDouble(),
      match: json['match'],

    );
  }
}
