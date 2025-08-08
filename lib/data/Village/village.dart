class Village {
  final int id;
  final String villageName;
  final String villageCode;
  final String villageType;
  final String parishName;
  final String subCountyName;
  final String countyName;
  final String districtName;
  final String subRegionName;
  final String regionName;

  Village({
    required this.id,
    required this.villageName,
    required this.villageCode,
    required this.villageType,
    required this.parishName,
    required this.subCountyName,
    required this.countyName,
    required this.districtName,
    required this.subRegionName,
    required this.regionName,
  });

  factory Village.fromJson(Map<String, dynamic> json) {
    return Village(
      id: json['id'] ?? 0,
      villageName: json['villageName'] ?? '',
      villageCode: json['villageCode'] ?? '',
      villageType: json['villageType'] ?? '',
      parishName: json['parishName'] ?? '',
      subCountyName: json['subCountyName'] ?? '',
      countyName: json['countyName'] ?? '',
      districtName: json['districtName'] ?? '',
      subRegionName: json['subRegionName'] ?? '',
      regionName: json['regionName'] ?? '',
    );
  }
}
