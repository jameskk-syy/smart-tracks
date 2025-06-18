import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class FacialAttendance extends StatefulWidget {
  const FacialAttendance({Key? key}) : super(key: key);

  @override
  State<FacialAttendance> createState() => _FacialAttendanceState();
}

class _FacialAttendanceState extends State<FacialAttendance> {
  File? _capturedImage;

  Future<void> _captureImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      setState(() {
        _capturedImage = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const redColor = Color(0xFFB40001);
    const yellowColor = Color(0xFFFFC107);

    return Scaffold(
      backgroundColor: redColor,
      body: Column(
        children: [
          // Header
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                            onTap: ()=> Navigator.pop(context),
                            child: const Icon(
                              Icons.arrow_back_ios_new_outlined,
                              color: Colors.white,
                            ),
                          ),
                      const SizedBox(width: 12),
                      const Text(
                        "Beneficiaries",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const Icon(Icons.account_circle_outlined, color: Colors.white),
                ],
              ),
            ),
          ),

          // Content Area
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Face/Image Placeholder or Captured Image
                    _capturedImage == null
                        ? Image.asset(
                            'assets/images/face.png',
                            height: 120,
                          )
                        : Image.file(
                            _capturedImage!,
                            height: 120,
                          ),
                    const SizedBox(height: 32),

                    // Title
                    const Text(
                      "Facial Recognition Scan",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: redColor,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Subtitle
                    const Text(
                      "Capture Beneficiary Photo/Image\nto Clock In/Out",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.black54),
                    ),
                    const SizedBox(height: 48),

                    // Capture (Clock In/Out) Button
                    ElevatedButton(
                      onPressed: _captureImage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: redColor,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text(
                            "Clock In/Out",
                            style: TextStyle(color: yellowColor),
                          ),
                          Icon(
                            Icons.arrow_forward_ios_outlined,
                            color: yellowColor,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
