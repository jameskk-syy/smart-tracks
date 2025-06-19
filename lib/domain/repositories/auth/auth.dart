

import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:nusuf/domain/apis/api.dart';
import 'package:nusuf/domain/responses/auth/login.dart';


class AuthRepositorys {
  static final _storage = FlutterSecureStorage();

  static Future<LoginResponse> login(String username, String password) async {
    final url = Uri.parse("${ApiConstants.baseUrl}/authentication/login");

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': username,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final loginResponse = LoginResponse.fromJson(data);

        // Save token, role, and username (firstName)
        await _storage.write(key: 'token', value: loginResponse.entity.token);
        await _storage.write(
            key: 'role', value: loginResponse.entity.roles.first.name);
        await _storage.write(
            key: 'username', value: loginResponse.entity.firstName);

        return loginResponse;
      } else {
        throw Exception('Login failed: ${response.statusCode}');
      }
    } catch (error) {
      print("Login error: $error");
      throw Exception('Login error: $error');
    }
  }
}
