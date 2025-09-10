import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:nusuf/domain/bloc/fingerprint/bloc/user_bloc.dart';
import 'package:nusuf/domain/bloc/fingerprint/user.dart';
import 'package:nusuf/ui/pages/Enrollment/facial_enroll.dart';
import 'dart:async';

class EnrollBeneficiaryPage extends StatefulWidget {
  final String bodyStatus;
  final String phone;
  final String householdCount;
  final String ageGroup;
  final String longitude;
  final int id;
  final String fullName;
  final  String ninNumber;
  final String latitude;

  const EnrollBeneficiaryPage({
    super.key,
    required this.bodyStatus,
    required this.phone,
    required this.fullName,
    required this.householdCount,
    required this.ageGroup,
    required this.longitude,
    required this.ninNumber,
    required this.latitude,
    required this.id,
  });

  @override
  State<EnrollBeneficiaryPage> createState() => _EnrollBeneficiaryPageState();
}

class _EnrollBeneficiaryPageState extends State<EnrollBeneficiaryPage> {
  double progressValue = 0.1;
  Uint8List? _imageBytes;
  double _quality = 0;
  bool isDeviceOpened = false;
  bool _liveness = false;
  bool _isEnrolling = false;
  String fingerData = "";
  StreamSubscription? _enrollSubscription;
  UserBloc userBloc = UserBloc();

  @override
  void initState() {
    super.initState();
    //  _checkAndStartEnrollment();
  }

  // Future<void> _checkAndStartEnrollment() async {
  //   try {
  //     bool isReady = await FingerprintService.initDevice();

  //     if (isReady) {
  //       setState(() {
  //         isDeviceOpened = true;
  //       });

  //       _startEnroll(); // Device is ready, begin enrollment
  //     } else {
  //       Fluttertoast.showToast(msg: "Fingerprint device not opened");
  //     }
  //   } on FingerprintException catch (e) {
  //     Fluttertoast.showToast(msg: "Init failed: ${e.message}");
  //   } catch (e) {
  //     Fluttertoast.showToast(msg: "Unknown error: $e");
  //   }
  // }

  // void _startEnroll() async {
  //   setState(() {
  //     _isEnrolling = true;
  //   });

  //   try {
  //     _enrollSubscription = FingerprintService.streamEnroll().listen((
  //       scanData,
  //     ) {
  //       setState(() {
  //         _imageBytes = scanData.imageBytes;
  //         _quality = scanData.quality;
  //         _liveness = scanData.liveness;
  //         progressValue = _quality / 100;
  //       });
  //     });

  //     String? data = await FingerprintService.enroll(
  //       widget.phone,
  //       widget.id.toString(),
  //     );
  //     if (data != null) {
  //       print("my data is $data");
  //       final user = User(userId: "1003", firstName: "Elian", lastName: "Kimani", fingerDataBase64: data);
  //       userBloc.add(CreateUserEvent(user));
  //     }

  //     Fluttertoast.showToast(msg: 'Enrollment successful');
  //   } catch (e) {
  //     Fluttertoast.showToast(msg: 'Enrollment failed: $e');
  //   } finally {
  //     setState(() {
  //       _isEnrolling = false;
  //     });
  //   }
  // }

  @override
  void dispose() {
    _enrollSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const redColor = Color(0xFFB40001);
    const yellowColor = Color(0xFFFFC107);

    return Scaffold(
      backgroundColor: redColor,
      body: BlocConsumer<UserBloc, UserState>(
        bloc: userBloc,
        listener: (context, state) {},
        builder: (context, state) {
          return SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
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

                  // White Card Section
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
                        children: [
                          // Fingerprint Image
                          _imageBytes != null
                              ? Image.memory(_imageBytes!, height: 100)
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
                            "Scan Beneficiary Fingerprint\nto Complete Registration",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 24),

                          Text(
                            "${(progressValue * 100).toInt()}%",
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: redColor,
                            ),
                          ),
                          const SizedBox(height: 8),

                          LinearProgressIndicator(
                            value: progressValue,
                            minHeight: 6,
                            backgroundColor: yellowColor,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              redColor,
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Quality & Liveness Status
                          Text("Quality: ${_quality.toStringAsFixed(1)}%"),
                          const SizedBox(height: 4),
                          Text(
                            "Liveness: ${_liveness ? 'Live' : 'Fake'}",
                            style: TextStyle(
                              color: _liveness ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 48),

                          ElevatedButton(
                            onPressed:
                                _isEnrolling
                                    ? null
                                    : () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder:
                                              (_) => CaptureImagePage(
                                                id: widget.id,
                                                bodyStatus: widget.bodyStatus,
                                                phone: widget.phone,
                                                householdCount:
                                                    widget.householdCount,
                                                ageGroup: widget.ageGroup,
                                                ninNumber: widget.ninNumber,
                                                longitude: widget.longitude,
                                                latitude: widget.latitude,
                                              ),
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
                                Text(
                                  "Next",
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

                          ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: yellowColor,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: const [
                                Icon(
                                  Icons.arrow_back_ios_new,
                                  color: Colors.white,
                                ),
                                Text("Back", style: TextStyle(color: redColor)),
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
