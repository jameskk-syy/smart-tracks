import 'package:nusuf/data/beneficiaries/beneficiary.dart';
import 'package:nusuf/data/beneficiaries/beneficiarydata.dart';

class BeneficiarySingleResponse {
  final String message;
  final BeneficiaryEntity entity;
  final int statusCode;

  BeneficiarySingleResponse({
    required this.message,
    required this.entity,
    required this.statusCode,
  });

  factory BeneficiarySingleResponse.fromJson(Map<String, dynamic> json) {
    return BeneficiarySingleResponse(
      message: json['message'],
      statusCode: json['statusCode'],
      entity: BeneficiaryEntity.fromJson(json['entity']),
    );
  }
}
