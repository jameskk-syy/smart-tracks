import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:nusuf/domain/TokenChecker/tokenchecker.dart';
import 'package:nusuf/domain/apis/api.dart';
import 'package:nusuf/domain/auth_interceptor/auth_interceptor.dart';
import 'package:nusuf/domain/auth_interceptor/auth_otp_interceptor.dart';
import 'package:nusuf/domain/responses/Otpresponse/otp.dart';
import 'package:nusuf/domain/responses/Otpresponse/resetPassword.dart';
import 'package:nusuf/domain/responses/auth/login.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRepositorys {
  static final _storage = FlutterSecureStorage();

  static Future<LoginResponse> login(String username, String password) async {
    final url = Uri.parse("${ApiConstants.baseUrl}/authentication/login");
    print("Logging in with username: $username & password: $password");
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': username, 'password': password}),
      );
      print("Response status code: ${response.body}");
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final loginResponse = LoginResponse.fromJson(data);

        // Save token, role, and username (firstName)
        await _storage.write(key: 'token', value: loginResponse.entity.token);
        await _storage.write(
          key: 'role',
          value: loginResponse.entity.roles.first.name,
        );
        await _storage.write(
          key: 'username',
          value: loginResponse.entity.firstName,
        );
        // Store other data in SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('login_response', jsonEncode(data));
        return loginResponse;
      } else {
        final error = jsonDecode(response.body);
        throw error['message'] ?? 'Failed to login';
      }
    } catch (error) {
      throw error;
    }
  }

  static Future<Otp> verifyOtp(String OTP) async {
    final url = Uri.parse("${ApiConstants.baseUrl}/authentication/otp");
    final headers = await AuthOptInterceptor.getAuthHeaders();
    try {
      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode({'otp': OTP}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final otpResponse = Otp.fromJson(data);

        // Save token, role, and username (firstName)
        await _storage.write(key: 'token_new', value: otpResponse.authToken);
        // Store other data in SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('otp', jsonEncode(data));
        return Otp.fromJson(data);
      } else {
        final error = jsonDecode(response.body);
        throw error['message'] ?? 'Failed to verify';
      }
    } catch (error) {
      throw error;
    }
  }

  static Future<ResetPasswordResponse> resetFirstTimePassword(
    String previousPassword,
    String email,
    String password,
  ) async {
    final url = Uri.parse(
      "${ApiConstants.baseUrl}/authentication/update-password",
    );
   
    final headers = await AuthInterceptor.getAuthHeaders();
    print(
      "Resetting password for email: headers with previous password: $previousPassword",
    );
    try {
      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode({
          'previousPassword': previousPassword,
          'email': email,
          'password': password,
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ResetPasswordResponse.fromJson(data);
      } else {
         final error = jsonDecode(response.body);
        throw error['message'] ?? 'Failed to reset password';
      }
    } catch (error) {
      print("Login error: $error");
      throw error;
    }
  }

  static Future<ResetPasswordResponse> logoutEvent() async {
    final url = Uri.parse("${ApiConstants.baseUrl}/authentication/logout");
    final _secureStorage = FlutterSecureStorage();
    final token = await _secureStorage.read(key: 'token_new');
    print("Logging out with token: $token");

    // Optional: Check if token is expired
    final isExpired = TokenHelper(token: token).isTokenExpired();
    if (isExpired) {
      print("Token expired — logging out locally only");
      await _secureStorage.delete(key: 'token_new');
      // Return a fake success or handle it gracefully
      return ResetPasswordResponse(
        message: 'Logged out locally due to expired token',
        statusCode: 400,
      );
    }

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json', // Important!
        },
        // If backend expects a body, add it here:
        // body: jsonEncode({'refreshToken': refreshToken})
      );

      print("Logout response status: ${response.statusCode}");
      print("Logout response body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ResetPasswordResponse.fromJson(data);
      } else {
        throw Exception('logout failed ${response.statusCode}');
      }
    } catch (error) {
      print(" error: $error");
      throw Exception('logout error: $error');
    }
  }
}
