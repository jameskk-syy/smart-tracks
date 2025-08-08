import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nusuf/domain/apis/api.dart';
import 'package:nusuf/domain/responses/Verification/faceVerificationResponse.dart';

class VerificationFacial {
  static Future<FaceVerificationResponse> verifyFace(
    String capturedImage,
    String referenceImage,
  ) async {
    try {
      if (capturedImage.isEmpty || referenceImage.isEmpty) {
        throw Exception("Captured or reference image is missing.");
      }

      final url = Uri.parse("http://197.155.71.138:8020/verify");
     
  
     print("Response Status: ${referenceImage}");
      print("Response Body: ${capturedImage}");
      final body = jsonEncode({
        "img1": referenceImage,
        "img2": capturedImage,
      });

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      print("Response Status: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return FaceVerificationResponse.fromJson(decoded);
      } else {
        final errorBody = jsonDecode(response.body);
        final message = errorBody['message'] ?? 'Unknown error occurred';
        throw Exception('Verification failed: $message');
      }
    } catch (error) {
      print("Verification error: $error");
      throw Exception('Face verification error: $error');
    }
  }
}
