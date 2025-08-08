import 'package:nusuf/data/Village/village.dart';

class VillageResponses{
  final String message;
  final int statusCode;
  final List<Village> entity;

  VillageResponses({
    required this.message,
    required this.statusCode,
    required this.entity,
  });

  factory VillageResponses.fromJson(Map<String, dynamic> json) {
    return VillageResponses(
      message: json['message'],
      statusCode: json['statusCode'],
      entity: (json['entity'] as List<dynamic>)
          .map((v) => Village.fromJson(v))
          .toList(),
    );
  }
}
