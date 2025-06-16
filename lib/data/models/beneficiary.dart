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
  final String subCounty;
  final String parish;
  final String village;
  final String region;

  Beneficiary({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.idNumber,
    required this.phoneNumber,
    required this.age,
    required this.gender,
    required this.bodyStatus,
    required this.district,
    required this.county,
    required this.subCounty,
    required this.parish,
    required this.village,
    required this.region,
  });

  factory Beneficiary.fromJson(Map<String, dynamic> json) {
    return Beneficiary(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      idNumber: json['idNumber'],
      phoneNumber: json['phoneNumber'],
      age: json['age'],
      gender: json['gender'],
      bodyStatus: json['bodyStatus'],
      district: json['district'],
      county: json['county'],
      subCounty: json['subCounty'],
      parish: json['parish'],
      village: json['village'],
      region: json['region'],
    );
  }
}
