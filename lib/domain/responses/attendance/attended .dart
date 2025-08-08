class AttendanceEntity {
  final int id;
  final int? beneficiaryId;
  final String beneficiaryName;
  final int date;
  final int checkInTime;
  final int? checkOutTime;
  final String status;
  final String recordedBy;
  final String? location;

  AttendanceEntity({
    required this.id,
    this.beneficiaryId,
    required this.beneficiaryName,
    required this.date,
    required this.checkInTime,
    this.checkOutTime,
    required this.status,
    required this.recordedBy,
    this.location,
  });

  factory AttendanceEntity.fromJson(Map<String, dynamic> json) {
    return AttendanceEntity(
      id: json['id'],
      beneficiaryId: json['beneficiaryId'],
      beneficiaryName: json['beneficiaryName'] ?? '',
      date: json['date'],
      checkInTime: json['checkInTime'],
      checkOutTime: json['checkOutTime'],
      status: json['status'] ?? '',
      recordedBy: json['recordedBy'] ?? '',
      location: json['location'],
    );
  }
}

class AttendanceMarkResponse {
  final String message;
  final int statusCode;
  final AttendanceEntity entity;

  AttendanceMarkResponse({
    required this.message,
    required this.statusCode,
    required this.entity,
  });

  factory AttendanceMarkResponse.fromJson(Map<String, dynamic> json) {
    return AttendanceMarkResponse(
      message: json['message'] ?? '',
      statusCode: json['statusCode'] ?? 0,
      entity: AttendanceEntity.fromJson(json['entity']),
    );
  }
}
