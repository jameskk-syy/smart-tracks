class BeneficiaryEntity {
  final int id;
  final String firstName;
  final String lastName;
  final String idNumber;
  final String? dateOfBirth;
  final String gender;
  final String? phoneNumber;
  final int? noOfHouseHoldMembers;
  final String? community;
  final String district;
  final int age;
  final String bodyStatus;
  final String county;
  final String subCounty;
  final String parish;
  final String village;
  final String region;

  // Missing fields added below
  final String? ninNumber;
  final int? householdCount;
  final String? householdAgeGroup;
  final String? location;

  BeneficiaryEntity({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.idNumber,
    this.dateOfBirth,
    required this.gender,
    this.phoneNumber,
    this.noOfHouseHoldMembers,
    this.community,
    required this.district,
    required this.age,
    required this.bodyStatus,
    required this.county,
    required this.subCounty,
    required this.parish,
    required this.village,
    required this.region,
    this.ninNumber,
    this.householdCount,
    this.householdAgeGroup,
    this.location,
  });

  factory BeneficiaryEntity.fromJson(Map<String, dynamic> json) {
    return BeneficiaryEntity(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      idNumber: json['idNumber'],
      dateOfBirth: json['dateOfBirth'],
      gender: json['gender'],
      phoneNumber: json['phoneNumber'],
      noOfHouseHoldMembers: json['noOfHouseHoldMembers'],
      community: json['community'],
      district: json['district'],
      age: json['age'],
      bodyStatus: json['bodyStatus'],
      county: json['county'],
      subCounty: json['subCounty'],
      parish: json['parish'],
      village: json['village'],
      region: json['region'],
      ninNumber: json['ninNumber'],
      householdCount: json['householdCount'],
      householdAgeGroup: json['householdAgeGroup'],
      location: json['location'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'idNumber': idNumber,
      'dateOfBirth': dateOfBirth,
      'gender': gender,
      'phoneNumber': phoneNumber,
      'noOfHouseHoldMembers': noOfHouseHoldMembers,
      'community': community,
      'district': district,
      'age': age,
      'bodyStatus': bodyStatus,
      'county': county,
      'subCounty': subCounty,
      'parish': parish,
      'village': village,
      'region': region,
      'ninNumber': ninNumber,
      'householdCount': householdCount,
      'householdAgeGroup': householdAgeGroup,
      'location': location,
    };
  }
}
