import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nusuf/domain/responses/auth/login.dart';

class LoginStorageService {
  static const String _loginKey = 'login_response';

  /// Save the full LoginResponse JSON string to SharedPreferences
  static Future<void> saveLoginResponse(Map<String, dynamic> json) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(json);
    await prefs.setString(_loginKey, jsonString);
  }
  /// Get the LoginResponse object from stored JSON
  static Future<LoginResponse?> getLoginResponse() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_loginKey);

    if (jsonString != null) {
      final jsonData = jsonDecode(jsonString);
      return LoginResponse.fromJson(jsonData);
    }

    return null;
  }

  /// Clear the saved LoginResponse
  static Future<void> clearLoginResponse() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_loginKey);
  }
}
