import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

class EnrollPage extends StatefulWidget {
  const EnrollPage({super.key});

  @override
  _EnrollPageState createState() => _EnrollPageState();
}

class _EnrollPageState extends State<EnrollPage> {
  Uint8List? _imageBytes;
  double _quality = 0;
  bool _liveness = false;
  bool _isEnrolling = false;

  void _startEnroll() async {
    setState(() {
      _isEnrolling = true;
    });

    try {
      // Start listening to fingerprint scan updates
      // FingerprintService.streamEnroll().listen((scanData) {
      //   setState(() {
      //     _imageBytes = scanData.imageBytes;
      //     _quality = scanData.quality;
      //     _liveness = scanData.liveness;
      //   });
      // });

      // await FingerprintService.enroll("123", "John Doe");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Enrollment successful')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Enrollment failed: $e')),
      );
    } finally {
      setState(() {
        _isEnrolling = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Enroll Fingerprint")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _imageBytes != null
                ? Image.memory(_imageBytes!, height: 200)
                : Container(
              height: 200,
              color: Colors.grey[300],
              child: Center(child: Text("No image")),
            ),
            SizedBox(height: 20),
            LinearProgressIndicator(
              value: _quality / 100,
              minHeight: 10,
              backgroundColor: Colors.grey[300],
              color: _quality >= 50 ? Colors.green : Colors.red,
            ),
            SizedBox(height: 10),
            Text("Quality: ${_quality.toStringAsFixed(1)}%"),
            SizedBox(height: 10),
            Text("Liveness: ${_liveness ? 'Live' : 'Fake'}",
                style: TextStyle(
                  fontSize: 16,
                  color: _liveness ? Colors.green : Colors.red,
                )),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isEnrolling ? null : _startEnroll,
              child: Text(_isEnrolling ? "Enrolling..." : "Start Enrollment"),
            ),
          ],
        ),
      ),
    );
  }
}
