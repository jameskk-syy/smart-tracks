import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nusuf/domain/apis/api.dart';
import 'package:nusuf/domain/auth_interceptor/auth_interceptor.dart';
import 'package:nusuf/domain/repositories/Beneficiary/beneficiry_create.dart';
import 'package:nusuf/domain/responses/Otpresponse/village_response.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/beneficiary_all.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/single_benifical.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/villagecountrespo.dart';
import 'package:nusuf/domain/responses/projects/count_approved_response.dart';
import 'package:nusuf/domain/responses/projects/project_response.dart';

class BeneficiaryRepository {
  static Future<BeneficiaryResponse> getBeneficiaryByVillage(
    String village,
  ) async {
    try {
      final url = Uri.parse(
        "${ApiConstants.baseUrl}/beneficiary/get-beneficiary-by-parishName/$village",
      );
      final headers = await AuthInterceptor.getAuthHeaders();

      final response = await http.get(url, headers: headers);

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

  static Future<ApiResponse> getProjectCount(String village) async {
    try {
      final url = Uri.parse(
        "${ApiConstants.baseUrl}/projects/approved-opm-count/by-parish?parish_name=$village",
      );
      final headers = await AuthInterceptor.getAuthHeaders();

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        print("data: $decoded");
        return ApiResponse.fromJson(decoded);
      } else {
        throw Exception('Failed to find beneficiary: ${response.statusCode}');
      }
    } catch (error) {
      print("error: $error");
      throw Exception('Failed to find beneficiary: $error');
    }
  }

  static Future<BeneficiaryResponse> getBeneficiaryByVillageWithVilage(
    String village,
  ) async {
    try {
      final url = Uri.parse(
        "${ApiConstants.baseUrl}/beneficiary/get-beneficiaries-by-village-with-images?village=$village",
      );
      final headers = await AuthInterceptor.getAuthHeaders();

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final beneficiaryResponse = BeneficiaryResponse.fromJson(decoded);

        print("data james: ${beneficiaryResponse.entity[4].image}");

        return beneficiaryResponse;
      } else {
        throw Exception('Failed to find beneficiary: ${response.statusCode}');
      }
    } catch (error) {
      print("error: $error");
      throw Exception('Failed to find beneficiary: $error');
    }
  }

  static Future<VillageCount> getBeneficiaryCount(String village) async {
    try {
      final url = Uri.parse(
        "${ApiConstants.baseUrl}/beneficiary/get-beneficiary-count?village=$village",
      );
      final headers = await AuthInterceptor.getAuthHeaders();
      final response = await http.get(url, headers: headers);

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

  static Future<BeneficiarySingleResponse> getBeneficiaryById(String id) async {
    print("id ${id}");
    try {
      final url = Uri.parse(
        "${ApiConstants.baseUrl}/beneficiary/get-beneficiary/${id}",
      );
      final headers = await AuthInterceptor.getAuthHeaders();
      final response = await http.get(url, headers: headers);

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

  static Future<VillageResponses> getBeneficiaryVillages(
    String community,
  ) async {
    try {
      final url = Uri.parse(
        "${ApiConstants.baseUrl}/villages/get-villages-by-parish-name/$community",
      );
      final headers = await AuthInterceptor.getAuthHeaders();
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return VillageResponses.fromJson(decoded);
      } else {
        throw Exception('Failed to fetch beneficiary: ${response.statusCode}');
      }
    } catch (error) {
      print("error: $error");
      throw Exception('Failed to fetch beneficiary: $error');
    }
  }

  static Future<BeneficiaryCreateResponse> createBeneficiary({
    required String idNumber,
    required DateTime dateOfBirth,
    required String firstName,
    required String lastName,
    required String gender,
    required int age,
    required String bodyStatus,
    required String image,
    required int villageId,
    required String phoneNumber,
    required String geoLocation,
    required String ninNumber,
    required int houseHoldCount,
    required String householdAgeGroup,
  }) async {
    try {
      final url = Uri.parse(
        "${ApiConstants.baseUrl}/beneficiary/create-poi-uploads",
      );
      final headers = await AuthInterceptor.getAuthHeaders();
      final body = jsonEncode({
        "idNumber": idNumber,
        "dateOfBirth": dateOfBirth.toIso8601String(),
        "firstName": firstName,
        "lastName": lastName,
        "gender": gender,
        "age": age,
        "bodyStatus": bodyStatus,
        "image": image,
        "villageId": villageId,
        "phoneNumber": phoneNumber,
        "geoLocation": geoLocation,
        "ninNumber": ninNumber,
        "houseHoldCount": houseHoldCount,
        "householdAgeGroup": householdAgeGroup,
      });

      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body);
        return BeneficiaryCreateResponse.fromJson(decoded);
      } else {
        final error = jsonDecode(response.body);
        throw error['message'] ?? 'Failed to create beneficiary';
      }
    } catch (error) {
      print("error: $error");
      throw error;
    }
  }

  static Future<void> submitBeneficiaryData({
    required List<String> bioData,
    required String geoLocation,
    required String imageData,
    required String phoneNumber,
    required int id,
    required String ninNumber,
    required String bodyStatus,
    required int houseHoldCount,
    required int householdAgeGroup,
  }) async {
    try {
      final url = Uri.parse(
        "${ApiConstants.baseUrl}/beneficiary/onboarding/${id}",
      ); // Replace this

      final body = jsonEncode({
        "bioData": bioData,
        "geoLocation": geoLocation,
        "imageData": imageData,
        "phoneNumber": phoneNumber,
        "ninNumber": ninNumber,
        "bodyStatus": bodyStatus,
        "houseHoldCount": houseHoldCount,
        "householdAgeGroup": householdAgeGroup,
      });

      final headers = await AuthInterceptor.getAuthHeaders();

      final response = await http.patch(url, headers: headers, body: body);

      if (response.statusCode != 200) {
        throw Exception("Failed to submit data: ${response.body}");
      }
    } catch (e) {
      print("Submit error: $e");
      rethrow;
    }
  }
}
