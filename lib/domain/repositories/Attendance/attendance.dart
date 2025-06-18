import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nusuf/domain/apis/api.dart';
import 'package:nusuf/domain/responses/attendance/attendenance.dart';
import 'package:nusuf/ui/pages/attendance/id_identification.dart';

class AttendanceRepositorys {
  static Future<AttendanceResponses> getAttedanceByVillage(
    String village,
  ) async {
    try {
      final url = Uri.parse(
        "http://197.155.71.138:9571/api/v1/beneficiary/get-beneficiaries-by-village?village=Bulindo",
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
        "http://197.155.71.138:9571/api/v1/attendance/get-attendance-per-project/3",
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
}