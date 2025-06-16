// fingerprintService.dart
import 'dart:typed_data';
import 'package:flutter/services.dart';

class FingerprintService {
  static const MethodChannel _methodChannel = MethodChannel('com.example.nusuf/fingerprint');
  static const EventChannel _enrollStream = EventChannel('com.example.nusuf/enrollStream');
  static const EventChannel _verifyStream = EventChannel('com.example.nusuf/verifyStream');

  static Future<void> initDevice() async {
    try {
      await _methodChannel.invokeMethod("initializeDevice");
    } on PlatformException catch (e) {
      throw FingerprintException(e.code, e.message ?? 'Unknown error during initialization');
    }
  }

  static Future<void> enroll(String userId, String name) async {
    try {
      await _methodChannel.invokeMethod("enrollFingerprint", {
        "userId": userId,
        "name": name,
      });
    } on PlatformException catch (e) {
      throw FingerprintException(e.code, e.message ?? 'Unknown error during enrollment');
    }
  }

  static Future<dynamic> verify() async {
    try {
      final result = await _methodChannel.invokeMethod("verifyFingerprint");
      return result;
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