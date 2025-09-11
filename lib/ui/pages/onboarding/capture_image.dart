import 'dart:convert';
import 'dart:io';
import 'dart:ui'; // for blur
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_icon_snackbar/flutter_icon_snackbar.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:nusuf/domain/bloc/beneficiary/beneficiary_bloc.dart';
import 'package:nusuf/ui/pages/Enrollment/success_enroll.dart';

class CaptureEnrollImagePage extends StatefulWidget {
  final String idNumber;
  final DateTime dateOfBirth;
  final String firstName;
  final String lastName;
  final String gender;
  final int age;
  final String bodyStatus;
  final int villageId;
  final String phoneNumber;
  final String geoLocation;
  final String ninNumber;
  final int houseHoldCount;
  final String householdAgeGroup;
  final bool isPrimary;
  final String county;
  final String subCounty;
  final String householdId;
  final String district;
  final String region;
  final String parish;  

  const CaptureEnrollImagePage({
    super.key,
    required this.idNumber,
    required this.dateOfBirth,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.age,
    required this.bodyStatus,
    required this.villageId,
    required this.phoneNumber,
    required this.geoLocation,
    required this.ninNumber,
    required this.houseHoldCount,
    required this.householdAgeGroup, 
    required this.householdId, 
    required this.isPrimary, 
    required this.county, 
    required this.subCounty, 
    required this.district, 
    required this.region, 
    required this.parish,
  });

  @override
  State<CaptureEnrollImagePage> createState() => _CaptureEnrollImagePageState();
}

class _CaptureEnrollImagePageState extends State<CaptureEnrollImagePage>
    with WidgetsBindingObserver {
  File? _capturedImage;
  final BeneficiaryBloc _beneficiaryBloc = BeneficiaryBloc();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _captureImage() async {
    WidgetsBinding.instance.removeObserver(this);

    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.camera);

      if (pickedFile != null) {
        final inputImage = InputImage.fromFilePath(pickedFile.path);
        final faceDetector = FaceDetector(
          options: FaceDetectorOptions(
            performanceMode: FaceDetectorMode.accurate,
            enableTracking: false,
          ),
        );

        final faces = await faceDetector.processImage(inputImage);

        if (faces.isEmpty) {
          await faceDetector.close();
          if (!mounted) return;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("No face detected")));
          return;
        }

        final imageFile = File(pickedFile.path);
        final bytes = await imageFile.readAsBytes();
        final originalImage = img.decodeImage(bytes);

        if (originalImage == null) {
          await faceDetector.close();
          return;
        }

        final face = faces.first.boundingBox;

        final cropped = img.copyCrop(
          originalImage,
          x: face.left.toInt().clamp(0, originalImage.width),
          y: face.top.toInt().clamp(0, originalImage.height),
          width: face.width.toInt().clamp(
            1,
            originalImage.width - face.left.toInt(),
          ),
          height: face.height.toInt().clamp(
            1,
            originalImage.height - face.top.toInt(),
          ),
        );

        final croppedFile = File(pickedFile.path)
          ..writeAsBytesSync(img.encodeJpg(cropped));

        await faceDetector.close();

        if (!mounted) return;
        setState(() {
          _capturedImage = croppedFile;
        });
      }
    } finally {
      if (mounted) {
        WidgetsBinding.instance.addObserver(this);
      }
    }
  }

  Future<String?> _convertImageToBase64(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      return base64Encode(bytes);
    } catch (e) {
      print("Base64 conversion error: $e");
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    const redColor = Color(0xFFB40001);
    const yellowColor = Color(0xFFFFC107);

    return Scaffold(
      backgroundColor: redColor,
      body: BlocConsumer<BeneficiaryBloc, BeneficiaryState>(
        bloc: _beneficiaryBloc,
        listenWhen: (previous, current) => current is BeneficiaryActionState,
        buildWhen: (previous, current) => current is! BeneficiaryActionState,
        listener: (context, state) {
          if (state is BeneficiaryCreate) {
            setState(() => _isLoading = false);
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const SuccessPage()),
            );
          } else if (state is BeneficiaryAdderror) {
            setState(() => _isLoading = false);
            IconSnackBar.show(
              context,
              snackBarType: SnackBarType.fail,
              label: state.message ?? "Error occurred",
            );
          }
        },
        builder: (context, state) {
          return Stack(
            children: [
              Column(
                children: [
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 24,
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
                          const Icon(
                            Icons.account_circle_outlined,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      width: double.infinity,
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
                          children: [
                            _capturedImage == null
                                ? Image.asset(
                                    'assets/images/imagepic.png',
                                    height: 120,
                                  )
                                : Image.file(_capturedImage!, height: 120),
                            const SizedBox(height: 32),
                            const Text(
                              "Image Capture",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: redColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              "Capture Beneficiary Photo/Image\nto Complete Registration",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 48),
                            ElevatedButton(
                              onPressed: _captureImage,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: redColor,
                                minimumSize: const Size.fromHeight(48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              child: const Text(
                                "Capture Image",
                                style: TextStyle(color: yellowColor),
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: _isLoading
                                  ? null
                                  : () async {
                                      if (_capturedImage == null) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "Please capture an image first",
                                            ),
                                          ),
                                        );
                                        return;
                                      }

                                      final base64Image =
                                          await _convertImageToBase64(
                                            _capturedImage!,
                                          );

                                      if (base64Image == null) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "Failed to convert image.",
                                            ),
                                          ),
                                        );
                                        return;
                                      }

                                      setState(() => _isLoading = true);

                                      _beneficiaryBloc.add(
                                        BeneficiaryCreateEvent(
                                          idNumber: widget.idNumber,
                                          dateOfBirth: widget.dateOfBirth,
                                          firstName: widget.firstName,
                                          lastName: widget.lastName,
                                          gender: widget.gender,
                                          age: widget.age,
                                          bodyStatus: widget.bodyStatus,
                                          image: base64Image,
                                          villageId: widget.villageId,
                                          phoneNumber: widget.phoneNumber,
                                          geoLocation: widget.geoLocation,
                                          ninNumber: widget.ninNumber,
                                          houseHoldCount: widget.houseHoldCount,
                                          isPrimary: widget.isPrimary,
                                          county: widget.county,
                                          householdId: widget.householdId.toString(),
                                          subCounty: widget.subCounty,
                                          district: widget.district,
                                          region: widget.region,
                                          parish: widget.parish,
                                          householdAgeGroup: widget
                                              .householdAgeGroup
                                              .trim(),
                                        ),
                                      );
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: yellowColor,
                                minimumSize: const Size.fromHeight(48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              child: const Text(
                                "Complete Beneficiary Registration",
                                style: TextStyle(color: redColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_isLoading)
                Positioned.fill(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                    child: Container(
                      color: Colors.black.withOpacity(0.3),
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text(
                              "Processing...",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
