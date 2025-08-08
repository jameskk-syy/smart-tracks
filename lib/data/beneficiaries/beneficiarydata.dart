class BeneficiaryEntity {
  final int id;
  final String firstName;
  final String lastName;
  final String idNumber;
  final String? dateOfBirth; // Optional (formatted from int timestamp)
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
  final String? image;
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
    this.image,
    this.ninNumber,
    this.householdCount,
    this.householdAgeGroup,
    this.location,
  });

  factory BeneficiaryEntity.fromJson(Map<String, dynamic> json) {
    // Format date if it's an int timestamp
    String? formattedDob;
    if (json['dateOfBirth'] != null && json['dateOfBirth'] is int) {
      final dob = DateTime.fromMillisecondsSinceEpoch(json['dateOfBirth']);
      formattedDob =
          "${dob.year.toString().padLeft(4, '0')}-${dob.month.toString().padLeft(2, '0')}-${dob.day.toString().padLeft(2, '0')}";
    }

    return BeneficiaryEntity(
      id: json['id'] ?? 0,
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      idNumber: json['idNumber']?.toString() ?? '',
      dateOfBirth: formattedDob,
      gender: json['gender'] ?? '',
      phoneNumber: json['phoneNumber'] as String?,
      noOfHouseHoldMembers: json['noOfHouseHoldMembers'] as int?,
      community: json['community'] as String?,
      district: json['district'] ?? '',
      age: json['age'] ?? 0,
      bodyStatus: json['bodyStatus'] ?? '',
      county: json['county'] ?? '',
      subCounty: json['subCounty'] ?? '',
      parish: json['parish'] ?? '',
      village: json['village'] ?? '',
      region: json['region'] ?? '',
      image: json['image'] as String?,
      ninNumber: json['ninNumber'] as String?,
      householdCount: json['noOfHouseHoldMembers'] as int?, // redundant, for legacy support
      householdAgeGroup: json['householdAgeGroup'] as String?,
      location: json['village'] as String?, // redundant, for legacy support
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
      'image': image,
      'ninNumber': ninNumber,
      'householdCount': householdCount,
      'householdAgeGroup': householdAgeGroup,
      'location': location,
    };
  }
}
