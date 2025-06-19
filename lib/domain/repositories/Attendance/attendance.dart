import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nusuf/domain/apis/api.dart';
import 'package:nusuf/domain/responses/attendance/attended%20.dart';
import 'package:nusuf/domain/responses/attendance/attendenance.dart';
import 'package:nusuf/ui/pages/attendance/id_identification.dart';

class AttendanceRepositorys {
  static Future<AttendanceResponses> getAttedanceByVillage(
    String village,
  ) async {
    try {
      final url = Uri.parse(
        "${ApiConstants.baseUrl}/beneficiary/get-beneficiaries-by-village?village=Bulindo",
      );

      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        print("data: $decoded");
        return AttendanceResponses.fromJson(decoded);
      } else {
        throw Exception('Failed to find beneficiary: ${response.statusCode}');
      }
    } catch (error) {
      print("error: $error");
      throw Exception('Failed to find beneficiary: $error');
    }
  }
  static Future<AttendanceResponses> getAttedanceByProjectId(
    String village,
  ) async {
    try {
      final url = Uri.parse(
        "${ApiConstants.baseUrl}/attendance/get-attendance-by-village/bulindo",
      );

      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        print("data: $decoded");
        return AttendanceResponses.fromJson(decoded);
      } else {
        throw Exception('Failed to find beneficiary: ${response.statusCode}');
      }
    } catch (error) {
      print("error: $error");
      throw Exception('Failed to find beneficiary: $error');
    }
  }
  static Future<AttendanceMarkResponse> markAttendance({
  required int projectId,
  required String idNumber,
}) async {
  final url = Uri.parse(
    "http://197.155.71.138:9571/api/v1/attendance/mark-attendance/$idNumber",
  );

  final body = jsonEncode({
    "projectId": projectId,
  });

  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      return AttendanceMarkResponse.fromJson(decoded);
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Failed to mark attendance');
    }
  } catch (e) {
    throw Exception("Error marking attendance: $e");
  }
}

}