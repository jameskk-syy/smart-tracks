import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_icon_snackbar/flutter_icon_snackbar.dart';
import 'package:intl/intl.dart';
import 'package:nusuf/Core/Helper/db_helper.dart';
import 'package:nusuf/Core/internet%20connectivity/checkInternetConnection.dart';
import 'package:nusuf/data/beneficiaries/beneficiary.dart';
import 'package:nusuf/data/projects/project.dart';
import 'package:nusuf/domain/apis/UserLocalData/user_local_data.dart';
import 'package:nusuf/domain/bloc/projects/projects_bloc.dart';
import 'package:nusuf/ui/pages/dashboard.dart';
import 'package:nusuf/ui/pages/projects/project_details.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

class ProjectPage extends StatefulWidget {
  final String username;
  final String location;

  const ProjectPage({Key? key, required this.username, required this.location})
    : super(key: key);

  @override
  State<ProjectPage> createState() => _ProjectPageState();
}

class _ProjectPageState extends State<ProjectPage> {
  final ProjectsBloc _projectsBloc = new ProjectsBloc();
  TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  final DbHelper dbHelper = DbHelper();
  String villageName = "";
  String district = "";
  String user_name = "";
  String user_role = "";
  int projectId = 0;
  int userId = 0;
  bool isInternetAvailable = false;

  @override
  void initState() {
    super.initState();
    checkConnectionAndFetch();
  }

  void checkConnectionAndFetch() async {
    bool isConnected = await checkInternetConnection();
    final loginResponse = await LoginStorageService.getLoginResponse();
    setState(() {
      villageName = loginResponse?.entity.village ?? "";
      district = loginResponse?.entity.district ?? "";
      userId = loginResponse?.entity.id ?? 0;
      user_role = loginResponse?.entity.roles.first.name ?? "";
      user_name = "${loginResponse?.entity.firstName ?? ""} ${loginResponse?.entity.lastName ?? ""}";
      projectId = loginResponse?.entity.id ?? 0;
    });
    if (isConnected) {
      if (loginResponse?.entity.roles.first.name != "Project Leader") {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context2) => DashboardPage()),
        );
      }
      setState(() => isInternetAvailable = true);
      _projectsBloc.add(
        FetchProjectsAndCount(
          villageName: villageName,
          projectId: projectId,
          userId: userId,
        ),
      );

      // showTopSnackBar(
      //   Overlay.of(context),
      //   CustomSnackBar.success(message: "You are connected to internet"),
      // );
    } else {
      if (loginResponse?.entity.roles.first.name != "Project Leader") {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context2) => DashboardPage()),
        );
      }
      setState(() => isInternetAvailable = false);

      try {
        setState(() => isInternetAvailable = false);
        _projectsBloc.add(FetchOfflineProjects());
      } catch (e) {
        // showTopSnackBar(
        //   Overlay.of(context),
        //   CustomSnackBar.error(message: "Failed to load offline data: $e"),
        // );
        IconSnackBar.show(
          context,
          snackBarType: SnackBarType.fail,
          label: "Failed to load offline data: $e",
        );
      }

      IconSnackBar.show(
        context,
        snackBarType: SnackBarType.fail,
        label: "No internet connection",
      );

      // showTopSnackBar(
      //   Overlay.of(context),
      //   CustomSnackBar.error(message: "No internet connection"),
      // );
    }
  }

  @override
  void dispose() {
    _projectsBloc.close();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFFB40001);
    const yellowColor = Color(0xFFFEC200);
    const searchColor = Color(0xFFF5F5F5);

    return Scaffold(
      body: BlocConsumer<ProjectsBloc, ProjectsState>(
        bloc: _projectsBloc,
        listener: (context, state) {},
        builder: (context, state) {
          int beneficiaryCount = 0;
          int beneficiaryCounts = 0;
          int projectCount = 0;
          List<Project> projects = [];

          if (state is ProjectsLoaded) {
            projects = state.projects;
            projectCount = projects.length;
            beneficiaryCount = projects.fold(
              0,
              (sum, p) => (sum + p.budget).toInt(),
            );
          }

          final filteredProjects = projects
              .where(
                (p) => p.projectName.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ),
              )
              .toList();

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "All Projects",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text("Please select Project to proceed"),
                  const Divider(thickness: 1),
                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            user_name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        user_role,
                        style: const TextStyle(fontSize: 15),
                      ),
                    ],
                  ),
                  const Divider(thickness: 1),
                  const SizedBox(height: 12),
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
                  const Divider(thickness: 1),
                  const SizedBox(height: 16),
                  _StatCard(
                    title: "Total Funds",
                   count: NumberFormat('#,##0.00').format(beneficiaryCount),
                    color: primaryColor,
                    title2: "Allocated",
                  ),
                  _StatCard(
                    title: "Total Open",
                    count: projectCount.toString(),
                    color: yellowColor,
                    title2: "Projects",
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: "Search project",
                            suffixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            filled: true,
                            fillColor: searchColor,
                          ),
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value;
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        if (state is ProjectsLoading)
                          const Center(child: CircularProgressIndicator())
                        else if (filteredProjects.isEmpty)
                          const Center(child: Text("No projects found."))
                        else
                          ListView.builder(
                            itemCount: filteredProjects.length,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemBuilder: (context, index) {
                              final project = filteredProjects[index];
                              return _ProjectCard(
                                name: project.projectName,
                                location:
                                    (project.villageName?.isNotEmpty ?? false)
                                    ? project.villageName!
                                    : '',
                                projectId: project.projectId ?? '',
                                id: project.id,
                                beneficiariesList: project.beneficiaries,
                                beneficiaries:
                                    project.beneficiaries.length ?? 0,
                              );
                            },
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

class _StatCard extends StatelessWidget {
  final String title;
  final String title2;
  final String count;
  final Color color;

  const _StatCard({
    Key? key,
    required this.title,
    required this.title2,
    required this.count,
    required this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                ),
              ),
              Text(
                title2 == "Allocated" ? "UGX" : title2,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title2,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                ),
              ),
              Text(
                count.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final String name;
  final String location;
  final int id;
  final String projectId;
  final List<Beneficiary> beneficiariesList;
  final int beneficiaries;

  const _ProjectCard({
    Key? key,
    required this.name,
    required this.location,
    required this.id,
    required this.projectId,
    required this.beneficiaries,
    required this.beneficiariesList,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFFB40001);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProjectDetailsPage(
              projectId: projectId,
              beneficiariesList: beneficiariesList,
              id: id,
              location: location,
              projectName: name,
            ),
          ),
        );
      },
      child: Card(
        color: Colors.white,
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
        margin: const EdgeInsets.symmetric(vertical: 6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                flex: 3,
                child: Row(
                  children: [
                    Container(
                      width: 3,
                      height: 50,
                      color: const Color(0xFFFEC200),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            projectId,
                            style: const TextStyle(
                              fontSize: 14,
                              color: primaryColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                          Text(
                            name,
                            style: const TextStyle(fontSize: 14),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                          Text(
                            location,
                            style: const TextStyle(fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    beneficiaries.toString(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: primaryColor,
                    ),
                  ),
                  const Text("Beneficiaries", style: TextStyle(fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
