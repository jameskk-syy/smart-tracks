import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_icon_snackbar/flutter_icon_snackbar.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:nusuf/Core/internet%20connectivity/checkInternetConnection.dart';
import 'package:nusuf/domain/responses/alternativebeneficiaries.dart';
import 'package:path_provider/path_provider.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:nusuf/domain/bloc/beneficiary/beneficiary_bloc.dart';
import 'package:nusuf/ui/services/recognition_service.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';
import 'package:http/http.dart' as http;
import 'package:nusuf/data/beneficiaries/beneficiary.dart';

class FacialAttendance extends StatefulWidget {
  final String idNumber;
  final int projectId;
  final  String? id;

  const FacialAttendance({
    Key? key,
    required this.idNumber,
    required this.projectId,
    required this.id,
  }) : super(key: key);

  @override
  State<FacialAttendance> createState() => _FacialAttendanceState();
}

class _FacialAttendanceState extends State<FacialAttendance> {
  final BeneficiaryBloc _beneficiaryBloc = BeneficiaryBloc();
  File? _capturedImage;
  String? _fetchedImageBase64;
  bool _isVerifying = false;
  bool  _isPrimary = true;
  String alternativeId = "";
  bool _isModelLoaded = false;
  Interpreter? _interpreter;
  final FlutterTts flutterTts = FlutterTts();

  // Alternate Beneficiaries
  bool _useAlternative = false;
  bool _isLoadingAlternates = false;
  List<Beneficiary> _alternateBeneficiaries = [];

  String get alternateUrl =>
      "http://197.155.71.138:9571/api/v1/beneficiary/get-alternate-beneficiaries-by-id/${widget.id}";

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
      debugPrint("Model failed to load: $e");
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
        label: " No face detected",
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

      if (capturedImage == null || fetchedImage == null) {
        throw Exception("Image decoding failed");
      }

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

      if (similarity >= 0.65) {
        String  idMember =  "";
        if(_isPrimary){
          setState(() {
            idMember = widget.idNumber;
          });
           }
          else{
            setState(() {
              idMember = alternativeId;
            });
          }
        _beneficiaryBloc.add(
          MarkAttendanceEvent(
            projectId: widget.projectId,
            idNumber: idMember,
          ),
        );
      } else {
        IconSnackBar.show(
          context,
          snackBarType: SnackBarType.fail,
          label: "Image not the same",
        );
      }
    } catch (e) {
      IconSnackBar.show(
        context,
        snackBarType: SnackBarType.fail,
        label: "Verification failed",
      );
    }

    setState(() => _isVerifying = false);
  }

  Future<void> _fetchAlternateBeneficiaries() async {
    try {
      setState(() {
        _isLoadingAlternates = true;
      });

      final response = await http.get(Uri.parse(alternateUrl));
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final result = AlternateBeneficiaryResponse.fromJson(data);

        setState(() {
          _alternateBeneficiaries = result.entity
              .map((e) => Beneficiary.fromJson(e as Map<String, dynamic>))
              .toList();
        });
      } else {
        throw Exception('Failed to load alternate beneficiaries');
      }
    } catch (e) {
      debugPrint("Error fetching alternates: $e");
    } finally {
      setState(() {
        _isLoadingAlternates = false;
      });
    }
  }

  void _showBeneficiariesBottomSheet() async {
    await _fetchAlternateBeneficiaries();

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.75,
          child: _isLoadingAlternates
              ? const Center(child: CircularProgressIndicator())
              : _alternateBeneficiaries.isEmpty
              ? const Center(child: Text("No alternative beneficiaries found"))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _alternateBeneficiaries.length,
                  itemBuilder: (context, index) {
                    final beneficiary = _alternateBeneficiaries[index];
                    return Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.person)),
                        title: Text(
                          "${beneficiary.firstName} ${beneficiary.lastName}",
                        ),
                        subtitle: Text(
                          "ID: ${beneficiary.idNumber}\nPhone: ${beneficiary.phoneNumber}",
                        ),
                        onTap: () {
                          setState(() {
                            _isPrimary = false;
                            alternativeId = beneficiary.idNumber ?? "";
                          });
                          Navigator.pop(context);
                          _beneficiaryBloc.add(
                            ClassGetBeneficiaryEvent(
                              idNumber: beneficiary.idNumber ?? '',
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
   Future<void> _speak(String text) async {
    if (text.isNotEmpty) {
      await flutterTts.setLanguage("en-US");
      await flutterTts.setPitch(1.0);
      await flutterTts.setSpeechRate(0.5);
      await flutterTts.speak(text);
    }
  }

  Future<void> _stop() async {
    await flutterTts.stop();
  }

  String getLoadStatus() {
    if (!_isModelLoaded) return "Model not loaded";
    if (_fetchedImageBase64 == null) return "Fetched image not loaded";
    if (_capturedImage == null) return "";
    return "Ready for verification";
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
                debugPrint("Invalid base64 image: $e");
                setState(() => _fetchedImageBase64 = null);
              }
            } else {
              setState(() => _fetchedImageBase64 = null);
            }
          } else if (state is BeneficiaryError) {
            _speak(state.message);
            showTopSnackBar(
              Overlay.of(context),
              CustomSnackBar.error(message: state.message),
            );
          } else if (state is VerifyFacialImageSuccessState) {
            _speak(state.message);
            showTopSnackBar(
              Overlay.of(context),
              CustomSnackBar.success(message: state.message),
            );
          }
        },
        builder: (context, state) {
          return Column(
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
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_outlined,
                          color: Colors.white,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Text(
                        "Beneficiaries",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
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
                        // Capture Image Section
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
                        const SizedBox(height: 12),

                        //  Checkbox logic updated
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Checkbox(
                              value: _useAlternative,
                              onChanged: (value) {
                                setState(() {
                                  _useAlternative = value ?? false;
                                });
                                if (value == true) {
                                   setState(() {
                                     _isPrimary = false;
                                   });
                                  _showBeneficiariesBottomSheet();
                                } else {
                                  setState(() {
                                    _isPrimary = true;
                                  });
                                  _beneficiaryBloc.add(
                                    ClassGetBeneficiaryEvent(
                                      idNumber: widget.idNumber,
                                    ),
                                  );
                                }
                              },
                            ),
                            const Text(
                              "Use alternative beneficiary",
                              style: TextStyle(fontSize: 16),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Show fetched image preview
                        _fetchedImageBase64 != null
                            ? CircleAvatar(
                                radius: 40,
                                backgroundImage: MemoryImage(
                                  base64Decode(_fetchedImageBase64!),
                                ),
                              )
                            : const Column(
                                children: [
                                  CircleAvatar(
                                    radius: 40,
                                    child: Icon(Icons.person, size: 40),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    "No fetched image available",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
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
