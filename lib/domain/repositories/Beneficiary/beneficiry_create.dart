class BeneficiaryCreateResponse {
  final String message;
  final int statusCode;
  final BeneficiaryEntity? entity;

  BeneficiaryCreateResponse({
    required this.message,
    required this.statusCode,
    this.entity,
  });

  factory BeneficiaryCreateResponse.fromJson(Map<String, dynamic> json) {
    return BeneficiaryCreateResponse(
      message: json['message'] ?? '',
      statusCode: json['statusCode'] ?? 0,
      entity: json['entity'] != null
          ? BeneficiaryEntity.fromJson(json['entity'])
          : null,
    );
  }
}

class BeneficiaryEntity {
  final String idNumber;
  final DateTime? dateOfBirth;
  final String firstName;
  final String lastName;
  final String gender;
  final int age;
  final String bodyStatus;
  final String? image;
  final int? villageId;
  final String phoneNumber;
  final String geoLocation;
  final String ninNumber;
  final int houseHoldCount;
  final String householdAgeGroup;

  BeneficiaryEntity({
    required this.idNumber,
    this.dateOfBirth,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.age,
    required this.bodyStatus,
    this.image,
    this.villageId,
    required this.phoneNumber,
    required this.geoLocation,
    required this.ninNumber,
    required this.houseHoldCount,
    required this.householdAgeGroup,
  });

  factory BeneficiaryEntity.fromJson(Map<String, dynamic> json) {
    return BeneficiaryEntity(
      idNumber: json['idNumber'] ?? '',
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['dateOfBirth'])
          : null,
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      gender: json['gender'] ?? '',
      age: json['age'] ?? 0,
      bodyStatus: json['bodyStatus'] ?? '',
      image: json['image'],
      villageId: json['villageId'],
      phoneNumber: json['phoneNumber'] ?? '',
      geoLocation: json['geoLocation'] ?? '',
      ninNumber: json['ninNumber'] ?? '',
      houseHoldCount: json['houseHoldCount'] ?? 0,
      householdAgeGroup: json['householdAgeGroup'] ?? '',
    );
  }
}
