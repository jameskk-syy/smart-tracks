import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import 'package:nusuf/domain/bloc/beneficiary/beneficiary_bloc.dart';
import 'package:nusuf/ui/pages/Enrollment/success_enroll.dart';

class CaptureImagePage extends StatefulWidget {
  final String bodyStatus;
  final String phone;
  final String householdCount;
  final String ageGroup;
  final String longitude;
  final String ninNumber;
  final int id;
  final String latitude;

  const CaptureImagePage({
    super.key,
    required this.bodyStatus,
    required this.phone,
    required this.householdCount,
    required this.ageGroup,
    required this.longitude,
    required this.ninNumber,
    required this.latitude,
    required this.id,
  });

  @override
  State<CaptureImagePage> createState() => _CaptureImagePageState();
}

class _CaptureImagePageState extends State<CaptureImagePage> {
  File? _capturedImage;
  final BeneficiaryBloc _beneficiaryBloc = BeneficiaryBloc();

  Future<void> _captureImage() async {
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No face detected")),
        );
        return;
      }

      final imageFile = File(pickedFile.path);
      final bytes = await imageFile.readAsBytes();
      final originalImage = img.decodeImage(bytes);

      if (originalImage == null) return;

      final face = faces.first.boundingBox;

      final cropped = img.copyCrop(
        originalImage,
        x: face.left.toInt().clamp(0, originalImage.width),
        y: face.top.toInt().clamp(0, originalImage.height),
        width: face.width.toInt().clamp(1, originalImage.width - face.left.toInt()),
        height: face.height.toInt().clamp(1, originalImage.height - face.top.toInt()),
      );

      final croppedFile = File(pickedFile.path)
        ..writeAsBytesSync(img.encodeJpg(cropped));

      setState(() {
        _capturedImage = croppedFile;
      });

      await faceDetector.close();
    }
  }

  // Future<void> _initializeFingerprintDevice() async {
  //   try {
  //     await FingerprintService.initDevice();
  //   } catch (e) {}
  // }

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
      body: BlocProvider.value(
        value: _beneficiaryBloc,
        child: BlocConsumer<BeneficiaryBloc, BeneficiaryState>(
          listener: (context, state) {
            if (state is BeneficiarySubmissionSuccess) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const SuccessPage()),
              );
            } else if (state is BeneficiarySubmissionFailure) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            return Column(
              children: [
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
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
                        const Icon(Icons.account_circle_outlined, color: Colors.white),
                      ],
                    ),
                  ),
                ),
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
                          _capturedImage == null
                              ? Image.asset('assets/images/imagepic.png', height: 120)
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
                            style: TextStyle(fontSize: 14, color: Colors.black54),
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
                            onPressed: state is BeneficiaryLoading
                                ? null
                                : () async {
                                    if (_capturedImage == null) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content:
                                              Text("Please capture an image first"),
                                        ),
                                      );
                                      return;
                                    }

                                    final base64Image =
                                        await _convertImageToBase64(_capturedImage!);

                                    if (base64Image == null) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text("Failed to convert image."),
                                        ),
                                      );
                                      return;
                                    }

                                    _beneficiaryBloc.add(
                                      SubmitBeneficiaryData(
                                        id: widget.id,
                                        bioData: [],
                                        geoLocation:
                                            "${widget.latitude},${widget.longitude}",
                                        imageData: base64Image,
                                        phoneNumber: widget.phone,
                                        ninNumber: widget.ninNumber,
                                        bodyStatus: widget.bodyStatus,
                                        houseHoldCount: int.tryParse(
                                              widget.householdCount.trim(),
                                            ) ??
                                            0,
                                        householdAgeGroup: int.tryParse(
                                              widget.ageGroup.trim(),
                                            ) ??
                                            0,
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
                            child: state is BeneficiaryLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor:
                                          AlwaysStoppedAnimation<Color>(redColor),
                                    ),
                                  )
                                : const Text(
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
            );
          },
        ),
      ),
    );
  }
}
