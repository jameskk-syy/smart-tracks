import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_icon_snackbar/flutter_icon_snackbar.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nusuf/data/beneficiaries/beneficiary.dart';
import 'package:nusuf/domain/apis/UserLocalData/user_local_data.dart';
import 'package:nusuf/domain/bloc/projects/projects_bloc.dart';
import 'package:nusuf/ui/widgets/clock_mode.dart';

class ProjectDetailsPage extends StatefulWidget {
  final String projectId;
  final int id;
  final String location;
  final String projectName;
  final List<Beneficiary> beneficiariesList;

  const ProjectDetailsPage({
    super.key,
    required this.projectId,
    required this.id,
    required this.beneficiariesList,
    required this.location,
    required this.projectName,
  });

  @override
  State<ProjectDetailsPage> createState() => _ProjectDetailsPageState();
}

class _ProjectDetailsPageState extends State<ProjectDetailsPage> {
  final ProjectsBloc _projectsBloc = ProjectsBloc();
  File? _capturedImage;
  String villageName = "";
  String district = "";
  static const redColor = Color(0xFFB40001);
  static const yellowColor = Color(0xFFFFC107);

  final TextEditingController _searchController = TextEditingController();
  List<Beneficiary> _filteredList = [];
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    getVillage();
    saveId(widget.id.toString());
    _filteredList = widget.beneficiariesList;
    _searchController.addListener(_onSearchChanged);
  }
Future<void> saveId(String id) async {
  await _secureStorage.write(key: 'project_id', value: id);
}

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredList = widget.beneficiariesList.where((beneficiary) {
        final fullName = "${beneficiary.firstName} ${beneficiary.lastName}"
            .toLowerCase();
        final idNumber = beneficiary.idNumber.toLowerCase();
        return fullName.contains(query) || idNumber.contains(query);
      }).toList();
    });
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

  void getVillage() async {
    final loginResponse = await LoginStorageService.getLoginResponse();
    setState(() {
      villageName = loginResponse?.entity.village ?? "";
      district = loginResponse?.entity.district ?? "";
    });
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

  void _showBottomSheetProject(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return BlocConsumer<ProjectsBloc, ProjectsState>(
              bloc: _projectsBloc,
              listenWhen: (previous, current) => current is ProjectsActionState,
              buildWhen: (previous, current) => current is! ProjectsActionState,
              listener: (ctx, state) {
                if (state is ProjectsUpdateSuccess) {
                  Navigator.of(ctx).pop();
                  IconSnackBar.show(
                    context,
                    snackBarType: SnackBarType.success,
                    label: "Image uploaded successfully",
                  );
                } else if (state is ProjectsUpdateFailure) {
                  Navigator.of(ctx).pop();
                  IconSnackBar.show(
                    context,
                    snackBarType: SnackBarType.fail,
                    label: state.message,
                  );
                }
              },
              builder: (ctx, state) {
                return Container(
                  width: MediaQuery.of(ctx).size.width,
                  height: MediaQuery.of(ctx).size.height * 0.6,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        "Upload Project Progress Image Here",
                        style: TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 20),
                      Column(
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
                              color: _ProjectDetailsPageState.redColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "Capture Project Progress Photo/Image",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 48),
                          ElevatedButton(
                            onPressed: () async {
                              final picker = ImagePicker();
                              final pickedFile = await picker.pickImage(
                                source: ImageSource.camera,
                              );

                              if (pickedFile != null) {
                                setState(() {
                                  _capturedImage = File(pickedFile.path);
                                });
                                setModalState(() {}); // update bottomsheet UI
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  _ProjectDetailsPageState.redColor,
                              minimumSize: const Size.fromHeight(48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: const Text(
                              "Capture Image",
                              style: TextStyle(
                                color: _ProjectDetailsPageState.yellowColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: state is ProjectsLoading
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

                                    _projectsBloc.add(
                                      UploadProjectImageEvent(
                                        projectId: widget.id.toString(),
                                        base64Image: base64Image,
                                      ),
                                    );
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  _ProjectDetailsPageState.yellowColor,
                              minimumSize: const Size.fromHeight(48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: state is ProjectsLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        _ProjectDetailsPageState.redColor,
                                      ),
                                    ),
                                  )
                                : const Text(
                                    "Upload Image",
                                    style: TextStyle(
                                      color: _ProjectDetailsPageState.redColor,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  void _showBottomSheet(BuildContext context, {String? idNumber, String? id}) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      isScrollControlled: true,
      builder: (context) =>
          ClockInOutOptions(projectId: widget.id, idNumber: idNumber, id: id),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFFB40001);
    const yellowColor = Color(0xFFFEC200);
    const cardBackground = Color(0xFFFCECEC);

    return Scaffold(
      backgroundColor: primaryColor,
      body: Column(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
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
                        "Projects",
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
                      Icon(Icons.account_circle_outlined, color: Colors.white),
                    ],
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
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Project Details",
                                style: TextStyle(color: Colors.grey),
                              ),
                              Text(
                                widget.projectId,
                                style: const TextStyle(
                                  color: primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                widget.projectName,
                                style: const TextStyle(fontSize: 16),
                              ),
                              Text(
                                [
                                  if (district.isNotEmpty) district,
                                  if (villageName.isNotEmpty) villageName,
                                ].join(', '),
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                        Image.asset(
                          'assets/images/group.png',
                          width: 70,
                          height: 70,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _showBottomSheet(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: const [
                                Icon(
                                  Icons.access_time,
                                  color: yellowColor,
                                  size: 30,
                                ),
                                Text(
                                  "Clock In",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _showBottomSheet(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: yellowColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: const [
                                Icon(
                                  Icons.access_time,
                                  color: Colors.red,
                                  size: 30,
                                ),
                                Text(
                                  "Clock Out",
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Beneficiaries List",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        GestureDetector(
                          onTap: () => _showBottomSheetProject(context),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.add_a_photo,
                                color: Colors.red,
                                size: 20,
                              ),
                              SizedBox(width: 5),
                              Text(
                                "Upload Project Image",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: cardBackground,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: "Search by Name or ID",
                              suffixIcon: const Icon(Icons.search),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _filteredList.length,
                            itemBuilder: (context, index) {
                              final beneficiary = _filteredList[index];
                              return StaffCard(
                                name:
                                    "${beneficiary.firstName} ${beneficiary.lastName}",
                                location: widget.location,
                                id: beneficiary.idNumber,
                                onTap: () => _showBottomSheet(
                                  context,
                                  idNumber: beneficiary.idNumber,
                                  id: beneficiary.id.toString(),
                                ),
                              );
                            },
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
      ),
    );
  }
}

class StaffCard extends StatelessWidget {
  final String name;
  final String location;
  final String id;
  final VoidCallback onTap;

  const StaffCard({
    super.key,
    required this.name,
    required this.location,
    required this.id,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFFB40001);
    return GestureDetector(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(width: 3, height: 40, color: primaryColor),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 14)),
                    Text(
                      "From: $location",
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "ID",
                    style: const TextStyle(fontSize: 12, color: primaryColor),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    id,
                    style: const TextStyle(fontSize: 12, color: primaryColor),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
