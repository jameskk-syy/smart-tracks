class AttendanceResponses {
  final String message;
  final int statusCode;
  final List<AttendanceEntity> entity;

  AttendanceResponses({
    required this.message,
    required this.statusCode,
    required this.entity,
  });

  factory AttendanceResponses.fromJson(Map<String, dynamic> json) {
    return AttendanceResponses(
      message: json['message'],
      statusCode: json['statusCode'],
      entity: (json['entity'] as List)
          .map((e) => AttendanceEntity.fromJson(e))
          .toList(),
    );
  }
}

class AttendanceEntity {
  final String beneficiaryName;
  final String idNumber;
  final int date;
  final int checkInTime;
  final int checkOutTime;
  final String status;
  final String recordedBy;
  final String? location;

  AttendanceEntity({
    required this.beneficiaryName,
    required this.idNumber,
    required this.date,
    required this.checkInTime,
    required this.checkOutTime,
    required this.status,
    required this.recordedBy,
    this.location,
  });

  factory AttendanceEntity.fromJson(Map<String, dynamic> json) {
    return AttendanceEntity(
      beneficiaryName: json['beneficiaryName'],
      idNumber: json['idNumber'],
      date: json['date'],
      checkInTime: json['checkInTime'],
      checkOutTime: json['checkOutTime'],
      status: json['status'],
      recordedBy: json['recordedBy'],
      location: json['location'],
    );
  }
}
