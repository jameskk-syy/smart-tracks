import 'package:flutter/material.dart';
import 'package:nusuf/ui/pages/facial_enroll.dart';
import 'package:nusuf/ui/pages/success_enroll.dart';

class FacialAttendance extends StatefulWidget {
  const FacialAttendance({Key? key}) : super(key: key);

  @override
  State<FacialAttendance> createState() => _FacialAttendanceState();
}

class _FacialAttendanceState extends State<FacialAttendance> {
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
                children: const [
                  Row(
                    children: [
                      Icon(
                        Icons.arrow_back_ios_new_outlined,
                        color: Colors.white,
                      ),
                      SizedBox(width: 12),
                      Text(
                        "Beneficiaries",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  Icon(Icons.account_circle_outlined, color: Colors.white),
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
                    // Face/Image Placeholder
                    Image.asset(
                      'assets/images/face.png', // Your image asset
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

                    ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CaptureImagePage(),
                            ),
                          );
                        },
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
                            Text("Clock In/Out", style: TextStyle(color: yellowColor)),
                            Icon(
                              Icons.arrow_forward_ios_outlined,
                              color: yellowColor,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                    // Complete Registration Button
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
