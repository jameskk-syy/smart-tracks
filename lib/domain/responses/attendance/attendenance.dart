class AttendanceResponses {
  final String? message;
  final int? statusCode;
  final List<AttendanceEntity>? entity;

  AttendanceResponses({
    this.message,
    this.statusCode,
    this.entity,
  });

  factory AttendanceResponses.fromJson(Map<String, dynamic> json) {
    return AttendanceResponses(
      message: json['message'],
      statusCode: json['statusCode'],
      entity: (json['entity'] as List?)
          ?.map((e) => AttendanceEntity.fromJson(e))
          .toList(),
    );
  }
}

class AttendanceEntity {
  final String? beneficiaryFullName;
  final int? idNumber;
  final int? date;
  final int? checkInTime;
  final int? checkOutTime;
  final String? status;
  final String? recordedBy;
  final String? location;

  AttendanceEntity({
    this.beneficiaryFullName,
    this.idNumber,
    this.date,
    this.checkInTime,
    this.checkOutTime,
    this.status,
    this.recordedBy,
    this.location,
  });

  factory AttendanceEntity.fromJson(Map<String, dynamic> json) {
    return AttendanceEntity(
      beneficiaryFullName: json['beneficiaryName'],
      idNumber: json['beneficiaryId'],
      date: json['date'],
      checkInTime: json['checkInTime'],
      checkOutTime: json['checkOutTime'],
      status: json['status'],
      recordedBy: json['recordedBy'],
      location: json['location'],
    );
  }
}
