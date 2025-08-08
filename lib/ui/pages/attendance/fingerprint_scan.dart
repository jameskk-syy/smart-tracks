import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:nusuf/domain/bloc/fingerprint/bloc/user_bloc.dart';
import 'package:nusuf/domain/bloc/fingerprint/user.dart';

class FingerPrintAttendance extends StatefulWidget {
  final String idNumber;
  final int projectId;

  const FingerPrintAttendance({
    super.key,
    required this.idNumber,
    required this.projectId,
  });

  @override
  State<FingerPrintAttendance> createState() => _FingerPrintAttendanceState();
}

class _FingerPrintAttendanceState extends State<FingerPrintAttendance> {
  double progressValue = 0.1;
  double _quality = 0;
  bool _liveness = false;
  Uint8List? _fingerImage;
  bool _isVerifying = false;
  UserBloc _userBloc = UserBloc();
  List<User> users = [];
  String? _resultText;

  @override
  void initState() {
    super.initState();
    _userBloc.add(FetchAllUsersEvent());
  }

  // void _startVerification() async {
  //   setState(() {
  //     _isVerifying = true;
  //     _resultText = null;
  //   });

  //   try {
  //     FingerprintService.streamVerify().listen((scanData) {
  //       setState(() {
  //         _quality = scanData.quality;
  //         progressValue = _quality / 100;
  //         _fingerImage = scanData.imageBytes;
  //         _liveness = scanData.liveness;
  //       });
  //     });

  //     final result = await FingerprintService.verify(users);

  //     setState(() {
  //       _resultText =
  //           result['matched'] == true
  //               ? "Matched: ${result['userName']} (Similarity: ${result['lastName']}%)"
  //               : "No match found.";
  //     });
  //   } catch (e) {
  //     Fluttertoast.showToast(msg: "Verification failed: $e");
  //   } finally {
  //     setState(() {
  //       _isVerifying = false;
  //     });
  //   }
  // }
  @override
  Widget build(BuildContext context) {
    const redColor = Color(0xFFB40001);
    const yellowColor = Color(0xFFFFC107);

    return Scaffold(
      backgroundColor: redColor,
      body: BlocConsumer<UserBloc, UserState>(
        bloc: _userBloc,
        buildWhen: (previous, current) => current is! UserActionState,
        listenWhen: (previous, current) => current is UserActionState,
        listener: (context, state) {

          if(state is UserLoaded){
            setState(() {
               users.addAll(state.users);
            });
          }
          
        },
        builder: (context, state) {
          return SafeArea(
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
                              onTap: () => Navigator.pop(context),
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
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Fingerprint Icon or Live Image
                          _fingerImage != null
                              ? Image.memory(_fingerImage!, height: 100)
                              : Image.asset(
                                'assets/images/finger.png',
                                height: 100,
                              ),
                          const SizedBox(height: 24),

                          const Text(
                            "FingerPrint Scan",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: redColor,
                            ),
                          ),
                          const SizedBox(height: 8),

                          const Text(
                            "Scan Beneficiary Fingerprint\nto Clock In/Out",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Progress Bar & Quality
                          LinearProgressIndicator(
                            value: progressValue,
                            minHeight: 6,
                            backgroundColor: yellowColor,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              redColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text("Quality: ${_quality.toInt()}%"),
                          const SizedBox(height: 4),

                          // Liveness Status
                          Text(
                            "Liveness: ${_liveness ? 'Live' : 'Fake'}",
                            style: TextStyle(
                              color: _liveness ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Result
                          if (_resultText != null) ...[
                            Text(
                              _resultText!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],

                          // Clock In/Out Button
                          ElevatedButton(
                            onPressed: _isVerifying ? null : null,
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
                                Icon(Icons.fingerprint, color: yellowColor),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
