import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:nusuf/domain/bloc/beneficiary/beneficiary_bloc.dart';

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

  @override
  void initState() {
    super.initState();
    _beneficiaryBloc.add(ClassGetBeneficiaryEvent(idNumber: widget.idNumber));
  }

  Future<void> _captureImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      setState(() {
        _capturedImage = File(pickedFile.path);
      });
    }
  }

  Future<String> processAndEncodeImage(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) throw Exception("Failed to decode image");

    final resized = img.copyResize(decoded, width: 300);
    final compressedJpg = img.encodeJpg(resized, quality: 85);

    return base64Encode(compressedJpg);
  }

  void _verifyImages() async {
    if (_capturedImage == null || _fetchedImageBase64 == null) return;

    setState(() => _isVerifying = true);

    try {
      final capturedBase64 = await processAndEncodeImage(_capturedImage!);

      _beneficiaryBloc.add(
        VerifyFacialImageEvent(
          projectId: widget.projectId,
          idNumber: widget.idNumber,
          capturedImageBase64: capturedBase64,
          referenceImageBase64: _fetchedImageBase64!,
        ),
      );
    } catch (e) {
      setState(() => _isVerifying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Image processing failed: $e")),
      );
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
          if (state is VerifyFacialImageSuccessState ||
              state is VerifyFacialImageFailedState) {
            setState(() => _isVerifying = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state is VerifyFacialImageSuccessState
                      ? 'Face verified successfully'
                      : 'Face verification failed',
                ),
                backgroundColor: state is VerifyFacialImageSuccessState
                    ? Colors.green
                    : Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is SingleBeneficiaryLoaded) {
            _fetchedImageBase64 ??= state.response.entity.image;
          }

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
                            child: const Icon(Icons.arrow_back_ios_new_outlined, color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            "Beneficiaries",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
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
                        // Image Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_fetchedImageBase64 != null)
                              GestureDetector(
                                onTap: _captureImage,
                                child: _capturedImage == null
                                    ? Image.asset('assets/images/face.png', height: 120, width: 120)
                                    : Image.file(
                                        _capturedImage!,
                                        height: 120,
                                        width: 120,
                                        fit: BoxFit.cover,
                                      ),
                              )
                            else
                              const CircularProgressIndicator(),

                            const SizedBox(width: 16),

                            
                          ],
                        ),
                        const SizedBox(height: 32),
                        const Text(
                          "Facial Recognition Scan",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: redColor),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Tap image to capture photo\nThen clock in/out to verify",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: Colors.black54),
                        ),
                        const SizedBox(height: 48),

                        // Verify Button
                        ElevatedButton(
                          onPressed: (_fetchedImageBase64 == null || _isVerifying || _capturedImage == null)
                              ? null
                              : _verifyImages,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: redColor,
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          ),
                          child: _isVerifying
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(yellowColor),
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: const [
                                    Text("Clock In/Out", style: TextStyle(color: yellowColor)),
                                    Icon(Icons.arrow_forward_ios_outlined, color: yellowColor),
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
