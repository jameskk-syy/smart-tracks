import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_icon_snackbar/flutter_icon_snackbar.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:nusuf/Core/internet%20connectivity/checkInternetConnection.dart';
import 'package:path_provider/path_provider.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

import 'package:nusuf/domain/bloc/beneficiary/beneficiary_bloc.dart';
import 'package:nusuf/ui/pages/dashboard.dart';
import 'package:nusuf/ui/services/recognition_service.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

class FacialAttendance extends StatefulWidget {
  final String idNumber;
  final int projectId;

  const FacialAttendance({
    Key? key,
    required this.idNumber,
    required this.projectId,
  }) : super(key: key);

  @override
  State<FacialAttendance> createState() => _FacialAttendanceState();
}

class _FacialAttendanceState extends State<FacialAttendance> {
  final BeneficiaryBloc _beneficiaryBloc = BeneficiaryBloc();
  File? _capturedImage;
  String? _fetchedImageBase64;
  bool _isVerifying = false;
  bool faceNotSame=  false;
  bool _isModelLoaded = false;
  Interpreter? _interpreter;

  @override
  void initState() {
    super.initState();
    _loadModel();
    _loadBeneficiary();
  }

  void _loadBeneficiary() async {
    final isConnected = await checkInternetConnection();
    if (isConnected) {
      _beneficiaryBloc.add(ClassGetBeneficiaryEvent(idNumber: widget.idNumber));
    } else {
      _beneficiaryBloc.add(LoadBeneficiaryOffline(widget.idNumber));
    }
  }

  Future<void> _loadModel() async {
    try {
      _interpreter = await RecognitionService.loadFaceNetModel(
        'assets/images/mobilefacenet.tflite',
      );
      setState(() => _isModelLoaded = true);
    } catch (e) {
      debugPrint("❌ Model failed to load: $e");
    }
  }

  Future<void> _captureImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile == null) return;

    final inputImage = InputImage.fromFilePath(pickedFile.path);
    final faceDetector = FaceDetector(
      options: FaceDetectorOptions(performanceMode: FaceDetectorMode.accurate),
    );
    final faces = await faceDetector.processImage(inputImage);

    if (faces.isEmpty) {
      IconSnackBar.show(
        context,
        snackBarType: SnackBarType.fail,
        label: "❌ No face detected",
      );
      return;
    }

    final face = faces.first.boundingBox;
    final bytes = await File(pickedFile.path).readAsBytes();
    final originalImage = img.decodeImage(bytes);

    if (originalImage == null) return;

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

    final tempDir = await getTemporaryDirectory();
    final croppedFile = await File(
      '${tempDir.path}/captured_face.jpg',
    ).writeAsBytes(img.encodeJpg(cropped));

    setState(() {
      _capturedImage = croppedFile;
    });

    await faceDetector.close();
  }

  Future<void> _verifyImages() async {
    if (_capturedImage == null ||
        _fetchedImageBase64 == null ||
        _interpreter == null)
      return;

    setState(() => _isVerifying = true);

    try {
      final capturedBytes = await _capturedImage!.readAsBytes();
      final fetchedBytes = base64Decode(_fetchedImageBase64!);

      final capturedImage = img.decodeImage(capturedBytes);
      final fetchedImage = img.decodeImage(fetchedBytes);

      if (capturedImage == null || fetchedImage == null)
        throw Exception("Image decoding failed");

      final resizedCaptured = img.copyResize(
        capturedImage,
        width: 112,
        height: 112,
      );
      final resizedFetched = img.copyResize(
        fetchedImage,
        width: 112,
        height: 112,
      );

      final processedCapturedBytes = Uint8List.fromList(
        img.encodeJpg(resizedCaptured),
      );
      final processedFetchedBytes = Uint8List.fromList(
        img.encodeJpg(resizedFetched),
      );

      final capturedEmbedding = await RecognitionService.extractEmbedding(
        interpreter: _interpreter!,
        imageBytes: processedCapturedBytes,
      );

      final fetchedEmbedding = await RecognitionService.extractEmbedding(
        interpreter: _interpreter!,
        imageBytes: processedFetchedBytes,
      );

      final similarity = RecognitionService.cosineSimilarity(
        capturedEmbedding,
        fetchedEmbedding,
      );

      print("my  similarity is $similarity");

      if (similarity >= 0.65) {
        _beneficiaryBloc.add(
          MarkAttendanceEvent(
            projectId: widget.projectId,
            idNumber: widget.idNumber,
          ),
        );
        // showTopSnackBar(
        //   Overlay.of(context),
        //   CustomSnackBar.success(message: "✅ Face verified successfully"),
        // );
        // IconSnackBar.show(
        //   context,
        //   snackBarType: SnackBarType.success,
        //   label: "✅ Face verified successfully",
        // );
      } else {
        // showTopSnackBar(
        //   Overlay.of(context),
        //   CustomSnackBar.error(
        //     message:
        //         "❌ Face verification failed (Similarity: ${similarity.toStringAsFixed(3)})",
        //   ),
        // );
        IconSnackBar.show(
          context,
          snackBarType: SnackBarType.fail,
          label: "Image not the same",
        );
      }
    } catch (e) {
      // showTopSnackBar(
      //   Overlay.of(context),
      //   CustomSnackBar.error(message: "Verification failed"),
      // );
      IconSnackBar.show(
        context,
        snackBarType: SnackBarType.fail,
        label: "Verification failed",
      );
    }

    setState(() => _isVerifying = false);
  }

  String getLoadStatus() {
    if (!_isModelLoaded) return "❌ Model not loaded";
    if (_fetchedImageBase64 == null) return "❌ Fetched image not loaded";
    if (_capturedImage == null) return "❌ Captured image not loaded";
    return "✅ Ready for verification";
  }

  @override
  Widget build(BuildContext context) {
    const redColor = Color(0xFFB40001);
    const yellowColor = Color(0xFFFFC107);

    return Scaffold(
      backgroundColor: redColor,
      body: BlocConsumer<BeneficiaryBloc, BeneficiaryState>(
        bloc: _beneficiaryBloc,
        listener: (context, state) {
          if (state is SingleBeneficiaryLoaded) {
            final rawImage = state.response.entity.image;
            if (rawImage != null && rawImage.isNotEmpty) {
              final cleaned = rawImage.trim().replaceAll(RegExp(r'\s+'), '');
              try {
                base64Decode(cleaned);
                setState(() => _fetchedImageBase64 = cleaned);
              } catch (e) {
                debugPrint("❌ Invalid base64 image: $e");
              }
            }
          } else if (state is BeneficiaryError) {

            showTopSnackBar(
              Overlay.of(context),
              CustomSnackBar.error(message: state.message),
            );
          } else if (state is VerifyFacialImageSuccessState) {
            showTopSnackBar(
              Overlay.of(context),
              CustomSnackBar.success(message: "Attendance marked successfully"),
            );
            // Navigator.pop(context);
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
                        IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_outlined,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        ),
                      const Text(
                        "Beneficiaries",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const Icon(Icons.account_circle_outlined, color: Colors.white),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Container(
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: _captureImage,
                              child: _capturedImage == null
                                  ? Image.asset(
                                      'assets/images/face.png',
                                      height: 120,
                                      width: 120,
                                    )
                                  : Image.file(
                                      _capturedImage!,
                                      height: 120,
                                      width: 120,
                                      fit: BoxFit.cover,
                                    ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        const Text(
                          "Facial Recognition Scan",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: redColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Tap image to capture photo\nThen clock in/out to verify",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: Colors.black54),
                        ),
                        const SizedBox(height: 48),
                        Text(
                          getLoadStatus(),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed:
                              (_fetchedImageBase64 == null ||
                                  _capturedImage == null ||
                                  !_isModelLoaded ||
                                  _isVerifying)
                              ? null
                              : _verifyImages,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: redColor,
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: _isVerifying
                              ? const CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation(
                                    yellowColor,
                                  ),
                                )
                              : const Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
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
                      ],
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
