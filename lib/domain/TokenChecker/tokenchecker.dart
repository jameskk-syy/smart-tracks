import 'dart:convert';

class TokenHelper {
  final String? token;
  TokenHelper({required this.token});

  bool isTokenExpired() {
    if (token == null || token!.isEmpty) return true;

    try {
      final parts = token!.split('.');
      if (parts.length != 3) return true;

      final payload = _decodeBase64(parts[1]);
      final payloadMap = json.decode(payload);

      if (payloadMap is! Map<String, dynamic>) return true;

      final exp = payloadMap['exp'];
      if (exp == null) return true;

      final expiryDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      final now = DateTime.now();

      print('🔐 Token expires at: $expiryDate');
      print('⏱️ Current time:     $now');

      return now.isAfter(expiryDate);
    } catch (e) {
      print('❌ Token decoding error: $e');
      return true;
    }
  }

  String _decodeBase64(String str) {
    String output = str.replaceAll('-', '+').replaceAll('_', '/');
    switch (output.length % 4) {
      case 0:
        break;
      case 2:
        output += '==';
        break;
      case 3:
        output += '=';
        break;
      default:
        throw Exception('Invalid base64 string');
    }
    return utf8.decode(base64Url.decode(output));
  }
}
