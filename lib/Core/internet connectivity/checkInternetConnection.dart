import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';

Future<bool> checkInternetConnection() async {
  // Step 1: Check if connected to any network (WiFi or mobile)
  var connectivityResult = await Connectivity().checkConnectivity();

  if (connectivityResult == ConnectivityResult.none) {
    return false; // Not connected to any network
  }

  // Step 2: Test real internet access (not just local network)
  try {
    // Make a real DNS lookup
    final result = await InternetAddress.lookup('example.com').timeout(
      Duration(seconds: 5),
      onTimeout: () => [],
    );
    return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
  } on SocketException catch (_) {
    return false;
  } on TimeoutException catch (_) {
    return false;
  }
}
