import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nusuf/domain/apis/api.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/beneficiary_all.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/single_benifical.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/villagecountrespo.dart';

class BeneficiaryRepository {
  static Future<BeneficiaryResponse> getBeneficiaryByVillage(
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

  static Future<VillageCount> getBeneficiaryCount(String village) async {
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

  static Future<BeneficiarySingleResponse> getBeneficiaryById(String id) async {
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
        "http://172.16.8.34:3030/api/v1/beneficiary/onboarding/${id}",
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

      final response = await http.patch(
        url,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (response.statusCode != 200) {
        throw Exception("Failed to submit data: ${response.body}");
      }
    } catch (e) {
      print("Submit error: $e");
      rethrow;
    }
  }
}
