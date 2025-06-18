import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nusuf/data/projects/project.dart';
import 'package:nusuf/domain/apis/api.dart';
import 'package:nusuf/domain/responses/projects/project_count.dart';


class ProjectsRepository {
  static Future<List<Project>> getProjectsByVillage(String village) async {
  try {
    final url = Uri.parse(
      "${ApiConstants.baseUrl}/projects/by-village-name/$village",
    );

    final response = await http.get(
      url,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as List;
      print("data: $decoded");

      return decoded.map((e) => Project.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load projects: ${response.statusCode}');
    }
  } catch (error) {
    print("error: $error");
    throw Exception('Failed to load projects: $error');
  }
}


  static Future<VillageResponse> getProjectsCount(String village) async {
    try {
      final url = Uri.parse(
        "${ApiConstants.baseUrl}/projects/count/by-village-name/bulindo",
      );

      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        print("data count: $decoded");
        return VillageResponse.fromJson(decoded);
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

  // static Future<BeneficiarySingleResponse> getProjectsUserByProjectid(String id) async {
  //   print("id ${id}");
  //   try {
  //     final url = Uri.parse(
  //       "${ApiConstants.baseUrl}/beneficiary/get-beneficiary/${id}",
  //     );

  //     final response = await http.get(
  //       url,
  //       headers: {'Content-Type': 'application/json'},
  //     );

  //     if (response.statusCode == 200) {
  //       final decoded = jsonDecode(response.body);
  //       print("Single beneficiary data: $decoded");
  //       return BeneficiarySingleResponse.fromJson(decoded);
  //     } else {
  //       throw Exception('Failed to fetch beneficiary: ${response.statusCode}');
  //     }
  //   } catch (error) {
  //     print("error: $error");
  //     throw Exception('Failed to fetch beneficiary: $error');
  //   }
  // }
}
