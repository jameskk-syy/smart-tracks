 import 'package:nusuf/data/models/beneficiary.dart';
class BeneficiaryResponse {
  final String message;
  final List<Beneficiary> entity; // <- strongly typed list
  final int statusCode;

  BeneficiaryResponse({
    required this.message,
    required this.entity,
    required this.statusCode,
  });

  // ✅ Place the factory constructor here
  factory BeneficiaryResponse.fromJson(Map<String, dynamic> json) {
    var list = json['entity'] as List;
    List<Beneficiary> beneficiaries = list.map((i) => Beneficiary.fromJson(i)).toList();

    return BeneficiaryResponse(
      message: json['message'],
      statusCode: json['statusCode'],
      entity: beneficiaries,
    );
  }
}
