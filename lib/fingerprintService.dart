import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:nusuf/domain/bloc/fingerprint/user.dart';

class FingerprintService {
  static const MethodChannel _methodChannel = MethodChannel('com.example.nusuf/fingerprint');
  static const EventChannel _enrollStream = EventChannel('com.example.nusuf/enrollStream');
  static const EventChannel _verifyStream = EventChannel('com.example.nusuf/verifyStream');

  static Future<bool> initDevice() async {
    try {
      final result = await _methodChannel.invokeMethod("initializeDevice");
      return result == true;
    } on PlatformException catch (e) {
      throw FingerprintException(e.code, e.message ?? 'Unknown error during initialization');
    }
  }

  static Future<void> reconnectDevice() async {
    try {
      await _methodChannel.invokeMethod("reconnectDevice");
    } on PlatformException catch (e) {
      throw FingerprintException(e.code, e.message ?? 'Error during reconnect');
    }
  }

  static Future<String?> enroll(String userId, String name) async {
    try {
      final result = await _methodChannel.invokeMethod<String>("enrollFingerprint", {
        "userId": userId,
        "name": name,
      });

      if (result != null && result.startsWith("DUPLICATE_")) {
        throw FingerprintException("DUPLICATE", result.replaceFirst("DUPLICATE_", ""));
      }

      return result;
    } on PlatformException catch (e) {
      throw FingerprintException(e.code, e.message ?? 'Unknown error during enrollment');
    }
  }

static Future<dynamic> verify(List<User> users) async {
  try {
    final userList = users.map((u) => u.toJson()).toList();
    final result = await _methodChannel.invokeMethod("verifyFingerprint", {
      "users": userList,
    });
    return result; // Contains match result
  } on PlatformException catch (e) {
    throw FingerprintException(e.code, e.message ?? 'Unknown error during verification');
  }
}


  static Stream<FingerprintScanData> streamEnroll() {
    return _enrollStream.receiveBroadcastStream().map((event) {
      final Map<dynamic, dynamic> data = event;
      return FingerprintScanData(
        Uint8List.fromList(List<int>.from(data['image'])),
        data['quality']?.toDouble() ?? 0,
        data['liveness'] ?? false,
      );
    });
  }

  static Stream<FingerprintScanData> streamVerify() {
    return _verifyStream.receiveBroadcastStream().map((event) {
      final Map<dynamic, dynamic> data = event;
      return FingerprintScanData(
        Uint8List.fromList(List<int>.from(data['image'])),
        data['quality']?.toDouble() ?? 0,
        data['liveness'] ?? false,
      );
    });
  }
}

class FingerprintScanData {
  final Uint8List imageBytes;
  final double quality;
  final bool liveness;

  FingerprintScanData(this.imageBytes, this.quality, this.liveness);
}

class FingerprintException implements Exception {
  final String code;
  final String message;

  FingerprintException(this.code, this.message);

  @override
  String toString() => 'FingerprintException($code): $message';
}
