import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nusuf/domain/apis/api.dart';
import 'package:nusuf/domain/auth_interceptor/auth_interceptor.dart';
import 'package:nusuf/domain/repositories/Beneficiary/beneficiry_create.dart';
import 'package:nusuf/domain/responses/Otpresponse/village_response.dart';
import 'package:nusuf/domain/responses/alternativebeneficiaries.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/beneficiary_all.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/single_benifical.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/villagecountrespo.dart';
import 'package:nusuf/domain/responses/projects/count_approved_response.dart';
import 'package:nusuf/domain/responses/projects/project_response.dart';

class BeneficiaryRepository {
  static Future<BeneficiaryResponse> getBeneficiaryByVillage(
    String village, int page, int size, String sort,
  ) async {
    try {
      final url = Uri.parse(
        "${ApiConstants.baseUrl}/beneficiary/get-beneficiary-by-parishName-page-able/$village?page=$page&size=$size&sort=${sort}",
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

        return beneficiaryResponse;
      } else {
        throw Exception('Failed to find beneficiary: ${response.statusCode}');
      }
    } catch (error) {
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
        return VillageCount.fromJson(decoded);
      } else {
        throw Exception(
          'Failed to find beneficiary count: ${response.statusCode}',
        );
      }
    } catch (error) {
      throw Exception('Failed to find beneficiary count: $error');
    }
  }

  static Future<BeneficiarySingleResponse> getBeneficiaryById(String id) async {
    try {
      final url = Uri.parse(
        "${ApiConstants.baseUrl}/beneficiary/get-beneficiary/${id}",
      );
      final headers = await AuthInterceptor.getAuthHeaders();
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return BeneficiarySingleResponse.fromJson(decoded);
      } else {
        throw Exception('Failed to fetch beneficiary: ${response.statusCode}');
      }
    } catch (error) {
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
    required bool isPrimary, 
    required String county,
    required String subCounty, 
    required String district, 
    required String region, 
    required String parish, 
    required String householdId,
  }) async {
    try {
      final url = Uri.parse(
        "${ApiConstants.baseUrl}/beneficiary/create1",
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
        "isPrimary": isPrimary,
        "county": county,
        "subCounty": subCounty,
        "district": district,
        "region": region,
        "parish": parish,
        "householdId": householdId,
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
      rethrow;
    }
  }
   static Future<AlternateBeneficiaryResponse> getAlternateBeneficiaries(
    String userid
  ) async {
    try {
      final url = Uri.parse(
        "${ApiConstants.baseUrl}/beneficiary/get-alternate-beneficiaries-by-id/$userid",
      );
      final headers = await AuthInterceptor.getAuthHeaders();
      final response = await http.get(url, headers: headers);
 print("altResponse ${response.statusCode}");
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return AlternateBeneficiaryResponse.fromJson(decoded);
      } else {
        throw Exception('Failed to fetch alternative beneficiary: ${response.statusCode}');
      }
    } catch (error) {
      throw Exception('Failed to fetch  alternative  beneficiary: $error');
    }
  }
}
