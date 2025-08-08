import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_icon_snackbar/flutter_icon_snackbar.dart';
import 'package:nusuf/Core/Helper/db_helper.dart';
import 'package:nusuf/data/projects/project.dart';
import 'package:nusuf/domain/apis/UserLocalData/user_local_data.dart';
import 'package:nusuf/domain/bloc/Offline/bloc/datasync_bloc.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/beneficiary_all.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

class AttendanceSyncScreen extends StatefulWidget {
  const AttendanceSyncScreen({super.key});

  @override
  State<AttendanceSyncScreen> createState() => _AttendanceSyncScreenState();
}

class _AttendanceSyncScreenState extends State<AttendanceSyncScreen> {
  static const primaryRed = Color(0xFFB40001);
  static const yellow = Color(0xFFFEC200);
  static const lightRed = Color(0xFFF8DCDC);
  String villageName = "";
  String district = "";
  final DatasyncBloc _datasyncBloc = DatasyncBloc();

  int beneficiaryCount = 0;
  int projectCount = 0;

  bool isBeneficiariesLoading = false;
  bool isProjectsLoading = false;
  String community = "";
  late BeneficiaryResponse downloadedBeneficiaries;
  late List<Project> downloadedProjects;
  final dbHelper = DbHelper();

  void _onDownloadBeneficiaries() async {
    setState(() {
      isBeneficiariesLoading = true;
    });

    try {
      await dbHelper.insertBeneficiaries(downloadedBeneficiaries.entity);
      showTopSnackBar(
        Overlay.of(context),
        CustomSnackBar.success(message: "Beneficiaries saved locally!"),
      );
      print(
        "Beneficiaries saved locally: ${downloadedBeneficiaries.entity[4].image}",
      );
    } catch (e) {
      showTopSnackBar(
        Overlay.of(context),
        CustomSnackBar.error(message: "error  saving locally"),
      );
    } finally {
      setState(() {
        isBeneficiariesLoading = false;
      });
    }
  }

  void getVillage() async {
    final loginResponse = await LoginStorageService.getLoginResponse();
    setState(() {
      villageName = loginResponse?.entity.village ?? "";
      community = loginResponse?.entity.community ?? "";
      district = loginResponse?.entity.district ?? "";
    });
    if(loginResponse?.entity.roles.first.name == "COMMUNITY INITIATOR") {
      print("Community Initiator");
      _datasyncBloc.add(DataByCommunity(villageName: community));
    } else {
      print("Not Community Initiator");
      _datasyncBloc.add(DatasyncIntialEvent(villageName: community));
    }
  }

  void _onDownloadProjects() async {
    setState(() {
      isProjectsLoading = true;
    });

    try {
      await dbHelper.insertProjects(downloadedProjects);
      showTopSnackBar(
        Overlay.of(context),
        CustomSnackBar.success(message: "projects saved locally"),
      );
    } catch (e) {
      showTopSnackBar(
        Overlay.of(context),
        CustomSnackBar.error(message: "error  saving locally"),
      );
    } finally {
      setState(() {
        isProjectsLoading = false;
      });
    }
  }

  void _onUploadBeneficiaries() async {
    try {
      final response = await dbHelper.getAllBeneficiaries();
      for (var b in response) {
        print(b.image);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error reading beneficiaries: $e')),
      );
    }
  }

  void _onUploadAttendants() async {
    try {
      final response = await dbHelper.getAllProjects();
      for (var project in response) {
        print('Project: ${project.projectName}');
        for (var b in project.beneficiaries) {
          print("maina ${b.image}");
        }
      }

      // final  response2 =  await dbHelper.getBeneficiaryByIdNumber("738583454");
      // print("maina 2 ${response2?.image}");
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error reading projects: $e')));
    }
  }

  void _onSyncAll() {
  
  }

  @override
  void initState() {
    super.initState();
    getVillage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<DatasyncBloc, DatasyncState>(
        bloc: _datasyncBloc,
        listenWhen: (previous, current) => current is DatasyncActionState,
        buildWhen: (previous, current) => current is! DatasyncActionState,
        listener: (context, state) {
          if (state is DataSyncErrorState) {
            // ScaffoldMessenger.of(
            //   context,
            // ).showSnackBar(SnackBar(content: Text('Error: ${state.error}')));
            IconSnackBar.show(
              context,
              snackBarType: SnackBarType.fail,
              label: state.error,
            );
          }
        },
        builder: (context, state) {
          if (state is DataSyncLoadingState) {
            isBeneficiariesLoading = true;
            isProjectsLoading = true;
          }

          if (state is DataLoadedState) {
            beneficiaryCount = state.response.entity.length;
            projectCount = state.responses.length;
            downloadedBeneficiaries = state.response;
            downloadedProjects = state.responses;

            // Stop loading indicators after data load
            isBeneficiariesLoading = false;
            isProjectsLoading = false;
          }

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Data Sync",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: primaryRed,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Upload & Download Data to and from the Server",
                    style: TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                  const Divider(height: 24, thickness: 1),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.location_on, color: primaryRed, size: 20),
                          SizedBox(width: 4),
                          Text(
                            "Location:",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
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
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView(
                      children: [
                        SyncCard(
                          title: "Download Beneficiaries",
                          subtitle:
                              "CURRENT: $beneficiaryCount Added Beneficiaries",
                          backgroundColor: primaryRed,
                          iconColor: Colors.white,
                          textColor: Colors.white,
                          onTap: isBeneficiariesLoading
                              ? null
                              : _onDownloadBeneficiaries,
                          isLoading: isBeneficiariesLoading,
                        ),
                        SyncCard(
                          title: "Download Projects",
                          subtitle: "CURRENT: $projectCount Active Projects",
                          backgroundColor: primaryRed,
                          iconColor: Colors.white,
                          textColor: Colors.white,
                          onTap: isProjectsLoading ? null : _onDownloadProjects,
                          isLoading: isProjectsLoading,
                        ),
                        SyncCard(
                          title: "Upload Beneficiaries",
                          subtitle:
                              "CURRENT: $beneficiaryCount Updated Beneficiaries",
                          backgroundColor: yellow,
                          iconColor: Colors.black,
                          textColor: Colors.black,
                          onTap: _onUploadBeneficiaries,
                        ),
                        SyncCard(
                          title: "Upload Attendants",
                          subtitle: "CURRENT: 50 Updated Attendants",
                          backgroundColor: yellow,
                          iconColor: Colors.black,
                          textColor: Colors.black,
                          onTap: _onUploadAttendants,
                        ),
                        SyncCard(
                          title: "SYNC ALL",
                          subtitle: "",
                          backgroundColor: lightRed,
                          iconColor: primaryRed,
                          textColor: Colors.black,
                          onTap: _onSyncAll,
                        ),
                      ],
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

class SyncCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color backgroundColor;
  final Color iconColor;
  final Color textColor;
  final VoidCallback? onTap;
  final bool isLoading;

  const SyncCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.backgroundColor,
    required this.iconColor,
    required this.textColor,
    this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Texts
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (subtitle.isNotEmpty) const SizedBox(height: 4),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: TextStyle(color: textColor, fontSize: 13),
                  ),
              ],
            ),
            isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Icon(Icons.cloud_upload, color: iconColor, size: 28),
          ],
        ),
      ),
    );
  }
}
