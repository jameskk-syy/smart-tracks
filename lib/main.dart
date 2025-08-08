import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:nusuf/ui/pages/spash_screen.dart';
import 'enroll_page.dart';
import 'verify_page.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // _initializeFingerprintDevice();
    });
  }

  // Future<void> _initializeFingerprintDevice() async {
  //   try {
  //     await FingerprintService.initDevice();
  //     _showMessage("Fingerprint device initialized successfully.");
  //   } catch (e) {
  //     _showMessage("Error initializing fingerprint device: $e");
  //   }
  // }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: Duration(seconds: 3)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aratek Fingerprint Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: Builder(
        builder: (context) {
          return Splash();
        },
      ),
    );
  }
}
