import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'fingerprintService.dart';

class VerifyPage extends StatefulWidget {
  const VerifyPage({super.key});

  @override
  _VerifyPageState createState() => _VerifyPageState();
}

class _VerifyPageState extends State<VerifyPage> {
  double _quality = 0;
  bool _liveness = false;
  Uint8List? _fingerImage;
  bool _isVerifying = false;
  String? _resultText;

  void _startVerification() async {
    setState(() {
      _isVerifying = true;
      _resultText = null;
    });

    try {
      FingerprintService.streamVerify().listen((scanData) {
        setState(() {
          _quality = scanData.quality;
          _fingerImage = scanData.imageBytes;
          _liveness = scanData.liveness;
        });
      });

      final result = await FingerprintService.verify();

      setState(() {
        _resultText = result['matched'] == true
            ? "Matched: ${result['userName']} (Similarity: ${result['similarity']}%)"
            : "No match found.";
      });
    } catch (e) {
      Fluttertoast.showToast(msg: "Verification failed: $e");
    } finally {
      setState(() {
        _isVerifying = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Verification")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            _fingerImage != null
                ? Image.memory(_fingerImage!, width: 200, height: 200)
                : Placeholder(fallbackHeight: 200, fallbackWidth: 200),
            SizedBox(height: 20),
            LinearProgressIndicator(
              value: _quality / 100,
              minHeight: 10,
              backgroundColor: Colors.grey[300],
              color: _quality > 50 ? Colors.green : Colors.red,
            ),
            SizedBox(height: 10),
            Text("Quality: ${_quality.toInt()}%"),
            SizedBox(height: 10),
            Text("Liveness: ${_liveness ? 'Live' : 'Fake'}",
                style: TextStyle(
                  fontSize: 16,
                  color: _liveness ? Colors.green : Colors.red,
                )),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isVerifying ? null : _startVerification,
              child: Text(_isVerifying ? "Verifying..." : "Start Verification"),
            ),
            if (_resultText != null) ...[
              SizedBox(height: 20),
              Text(
                _resultText!,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              )
            ]
          ],
        ),
      ),
    );
  }
}
