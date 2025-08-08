import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthOptInterceptor {
  static final _secureStorage = FlutterSecureStorage();


  static Future<Map<String, String>> getAuthHeaders({
    Map<String, String>? extraHeaders,
  }) async {
    final token = await _secureStorage.read(key: 'token');
    final headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
      if (extraHeaders != null) ...extraHeaders,
    };
    return headers;
  }  
}
