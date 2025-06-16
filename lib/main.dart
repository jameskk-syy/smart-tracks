import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:nusuf/ui/pages/spash_screen.dart';
import 'enroll_page.dart';
import 'verify_page.dart';
import 'fingerprintService.dart';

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
    //  FingerprintService.initDevice();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aratek Fingerprint Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: Splash(),
    );
  }
}
