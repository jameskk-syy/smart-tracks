import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_icon_snackbar/flutter_icon_snackbar.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nusuf/Core/internet%20connectivity/checkInternetConnection.dart';
import 'package:nusuf/domain/apis/UserLocalData/user_local_data.dart';
import 'package:nusuf/domain/bloc/attendance/attendance_bloc.dart';

class AttendanceList extends StatefulWidget {
  const AttendanceList({Key? key}) : super(key: key);

  @override
  State<AttendanceList> createState() => _AttendanceListState();
}

class _AttendanceListState extends State<AttendanceList> {
  static const primaryColor = Color(0xFFB40001);
  final AttendanceBlocs _attendanceBlocs = AttendanceBlocs();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  String villageName = "";
  String district = "";
  bool isInternetAvailable = false;
  @override
  void initState() {
    super.initState();
    checkConnectionAndFetch();
  }

  Future<String?> getId() async {
  final token = await _secureStorage.read(key: 'project_id');
  return token;
}

  void checkConnectionAndFetch() async {
    bool isConnected = await checkInternetConnection();
    final loginResponse = await LoginStorageService.getLoginResponse();
    setState(() {
      villageName = loginResponse?.entity.village ?? "";
      district = loginResponse?.entity.district ?? "";
    });
    if (isConnected) {
      String ? projectId = await getId();
      setState(() => isInternetAvailable = true);
      if(projectId !=null){
      _attendanceBlocs.add(GetAllAtendance(projectId));
      }

      // showTopSnackBar(
      //   Overlay.of(context),
      //   CustomSnackBar.success(message: "You are connected to internet"),
      // );
    } else {
      setState(() => isInternetAvailable = false);

      try {} catch (e) {
        IconSnackBar.show(
          context,
          snackBarType: SnackBarType.fail,
          label: "Failed to load offline data",
        );
      }

      IconSnackBar.show(
        context,
        snackBarType: SnackBarType.fail,
        label: "No internet connection",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocConsumer<AttendanceBlocs, AttendanceStates>(
        bloc: _attendanceBlocs,
        listenWhen: (previous, current) => current is AttendanceActionState,
        buildWhen: (previous, current) => current is! AttendanceActionState,
        listener: (context, state) {},
        builder: (context, state) {
          if (state is AttendanceLoadingState) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is AttendanceLoadedState) {
            final data = state.response.entity;

            return SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Attendants",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          "View clock in and clock out time",
                          style: TextStyle(fontSize: 14, color: Colors.black87),
                        ),
                        const Divider(
                          color: Colors.grey,
                          thickness: 1,
                          height: 24,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: const [
                                Icon(Icons.location_on, color: primaryColor),
                                SizedBox(width: 4),
                                Text(
                                  "Location:",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 6),
                            Text(
                              [
                                if (district.isNotEmpty) district,
                                if (villageName.isNotEmpty) villageName,
                              ].join(', '),
                              style: const TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                        const Divider(
                          color: Colors.grey,
                          thickness: 1,
                          height: 12,
                        ),
                        const SizedBox(height: 6),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: data?.length,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemBuilder: (context, index) {
                        final attendee = data?[index];
                        return AttendanceCard(
                          id: attendee?.idNumber.toString() ?? 'N/A',
                          name:
                              attendee?.beneficiaryFullName ??
                              '', // Use the correct property for attendee's name
                          clockIn: attendee?.checkInTime != null
                              ? formatTime(attendee!.checkInTime!)
                              : 'N/A',
                          clockOut: attendee?.checkOutTime != null
                              ? formatTime(attendee!.checkOutTime!)
                              : 'N/A',
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          }

          if (state is AttendanceErrorState) {
            return Center(child: Text(state.error));
          }

          return const Center(child: Text("No data available."));
        },
      ),
    );
  }

  String formatTime(int timestamp) {
    final dt = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final suffix = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $suffix';
  }
}

class AttendanceCard extends StatelessWidget {
  final String id;
  final String name;
  final String clockIn;
  final String clockOut;

  const AttendanceCard({
    Key? key,
    required this.id,
    required this.name,
    required this.clockIn,
    required this.clockOut,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFFB40001);
    const cardColor = Color(0xFFF5F5F5);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left Side: ID and Name
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const Text(
                    "Name:",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: primaryColor,
                    ),
                  ),
                  SizedBox(width: 4),
                  Text(
                    "",
                    style: const TextStyle(fontSize: 12, color: primaryColor),
                  ),
                    ],
                  )
                ],
              ),
              const SizedBox(height: 4),
              Text(
                name,
                style: const TextStyle(fontSize: 14, color: Colors.black),
              ),
            ],
          ),

          // Right Side: Clock In/Out
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                children: [
                  const Text(
                    "CLOCK IN:",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: primaryColor,
                    ),
                  ),
                  Text(clockIn),
                ],
              ),
              const SizedBox(width: 6),
              Container(height: 40, width: 1, color: Colors.grey),
              const SizedBox(width: 6),
              Column(
                children: [
                  const Text(
                    "CLOCK OUT:",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: primaryColor,
                    ),
                  ),
                  Text(clockOut),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
