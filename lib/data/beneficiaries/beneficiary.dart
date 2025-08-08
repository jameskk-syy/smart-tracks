class Beneficiary {
  final int id;
  final String firstName;
  final String lastName;
  final String idNumber;
  final String? phoneNumber;
  final int age;
  final String gender;
  final String bodyStatus;
  final String district;
  final String county;
  final String? image;
  final String subCounty;
  final String parish;
  final String village;
  final String region;

  final int? noOfHouseHoldMembers;
  final int? ageGroup;
  final String? community;

  Beneficiary({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.idNumber,
    this.phoneNumber,
    required this.age,
    required this.gender,
    required this.bodyStatus,
    required this.district,
    required this.county,
    this.image,
    required this.subCounty,
    required this.parish,
    required this.village,
    required this.region,
    this.noOfHouseHoldMembers,
    this.ageGroup,
    this.community,
  });

  /// Helper to safely parse integers
  static int? tryParseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  factory Beneficiary.fromJson(Map<String, dynamic> json) {
    return Beneficiary(
      id: json['id'] ?? 0,
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      idNumber: json['idNumber'] ?? '',
      phoneNumber: json['phoneNumber'] as String?,
      age: json['age'] ?? 0,
      gender: json['gender'] ?? '',
      bodyStatus: json['bodyStatus'] ?? '',
      district: json['district'] ?? '',
      county: json['county'] ?? '', // make sure this field exists in response
      image: json['image'] != null && json['image'] != '' ? json['image'] : null,
      subCounty: json['subCounty'] ?? '', // make sure this field exists in response
      parish: json['parish'] ?? '',
      village: json['village'] ?? '',
      region: json['region'] ?? '',
      noOfHouseHoldMembers: tryParseInt(json['noOfHouseHoldMembers']),
      ageGroup: tryParseInt(json['ageGroup']),
      community: json['community'] as String?, // optional
    );
  }
}
