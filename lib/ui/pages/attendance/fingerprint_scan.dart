import 'package:flutter/material.dart';
import 'package:nusuf/ui/pages/Enrollment/facial_enroll.dart';

class FingerPrintAttendance extends StatefulWidget {
  final  String idNumber;
  final int projectId;
  const FingerPrintAttendance({Key? key, required this.idNumber, required this.projectId}) : super(key: key);

  @override
  State<FingerPrintAttendance> createState() => _FingerPrintAttendanceState();
}

class _FingerPrintAttendanceState extends State<FingerPrintAttendance> {
  double progressValue = 0.1; // 10%

  @override
  Widget build(BuildContext context) {
    const redColor = Color(0xFFB40001);
    const yellowColor = Color(0xFFFFC107);

    return Scaffold(
      backgroundColor: redColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Top Bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 40,
                ),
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
                    const Row(
                      children: [
                        Icon(Icons.notifications_none, color: Colors.white),
                        SizedBox(width: 12),
                        Icon(
                          Icons.account_circle_outlined,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // White container section
              Container(
                width: double.infinity,
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height - 120,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Fingerprint Icon
                      Image.asset('assets/images/finger.png', height: 100),
                      const SizedBox(height: 24),

                      // Title
                      const Text(
                        "FingerPrint Scan",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: redColor,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Subtitle
                      const Text(
                        "Scan Beneficiary Fingerprint\nto Clock In/Out",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: Colors.black54),
                      ),
                      const SizedBox(height: 48),

                      // Next Button
                      ElevatedButton(
                        onPressed: () {
                          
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

                      // Back Button
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
