import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nusuf/domain/apis/api.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/beneficiary_all.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/single_benifical.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/villagecountrespo.dart';

class ProjectsRepository {
  static Future<BeneficiaryResponse> getProjectsByVillage(
    String village,
  ) async {
    try {
      final url = Uri.parse(
        "http://172.16.8.34:3030/api/v1/beneficiary/get-beneficiaries-by-village?village=Makerere%20University",
      );

      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        print("data: $decoded");
        return BeneficiaryResponse.fromJson(decoded);
      } else {
        throw Exception('Failed to find beneficiary: ${response.statusCode}');
      }
    } catch (error) {
      print("error: $error");
      throw Exception('Failed to find beneficiary: $error');
    }
  }

  static Future<VillageCount> getProjectsCount(String village) async {
    try {
      final url = Uri.parse(
        "http://172.16.8.34:3030/api/v1/beneficiary/get-beneficiary-count?village=Makerere%20University",
      );

      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        print("data count: $decoded");
        return VillageCount.fromJson(decoded);
      } else {
        throw Exception(
          'Failed to find beneficiary count: ${response.statusCode}',
        );
      }
    } catch (error) {
      print("error: $error");
      throw Exception('Failed to find beneficiary count: $error');
    }
  }

  static Future<BeneficiarySingleResponse> getProjectsUserByProjectid(String id) async {
    print("id ${id}");
    try {
      final url = Uri.parse(
        "http://172.16.8.34:3030/api/v1/beneficiary/get-beneficiary/${id}",
      );

      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        print("Single beneficiary data: $decoded");
        return BeneficiarySingleResponse.fromJson(decoded);
      } else {
        throw Exception('Failed to fetch beneficiary: ${response.statusCode}');
      }
    } catch (error) {
      print("error: $error");
      throw Exception('Failed to fetch beneficiary: $error');
    }
  }
}
