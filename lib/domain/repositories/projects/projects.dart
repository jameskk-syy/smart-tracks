import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' as http_parser;
import 'package:nusuf/data/projects/project.dart';
import 'package:nusuf/domain/apis/api.dart';
import 'package:nusuf/domain/responses/projects/project_count.dart';
import 'package:nusuf/domain/responses/projects/project_response.dart';

class ProjectsRepository {
  static Future<List<Project>> getProjectsByVillage(String village) async {
    print("my  project  leader id  is : $village");
    try {
      final url = Uri.parse("${ApiConstants.baseUrl}/projects/led-by/$village");

      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final entityList = decoded['entity'] as List;
        print("data: $decoded");

        return entityList.map((e) => Project.fromJson(e)).toList();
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
        "${ApiConstants.baseUrl}/projects/count/by-village-name/$village",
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

  static Future<Map<String, dynamic>> uploadProjectImage(
    String projectId,
    String base64image,
  ) async {
    final url = Uri.parse(
      "${ApiConstants.baseUrl}/project-gallery/$projectId/upload",
    );

    // Decode the base64 image into raw bytes
    Uint8List imageBytes = base64Decode(base64image);

    // Create multipart request
    var request = http.MultipartRequest('POST', url);

    // Attach the image as a file
    request.files.add(
      http.MultipartFile.fromBytes(
        'images', // field name
        imageBytes,
        filename: 'project_image.jpg',
        contentType: http_parser.MediaType('image', 'jpeg'),
      ),
    );

    // Send the request and read the stream
    try {
      final streamedResponse = await request.send();
      final responseBody = await streamedResponse.stream
          .bytesToString(); // ✅ read stream ONCE

      final parsedBody = jsonDecode(responseBody);

      return {'statusCode': streamedResponse.statusCode, 'body': parsedBody};
    } catch (e) {
      throw Exception("Upload failed: $e");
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
