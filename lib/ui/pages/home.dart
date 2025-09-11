import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_icon_snackbar/flutter_icon_snackbar.dart';
import 'package:nusuf/Core/internet%20connectivity/checkInternetConnection.dart';
import 'package:nusuf/Core/Helper/db_helper.dart';
import 'package:nusuf/domain/apis/UserLocalData/user_local_data.dart';
import 'package:nusuf/domain/bloc/beneficiary/beneficiary_bloc.dart';
import 'package:nusuf/data/beneficiaries/beneficiary.dart';
import 'package:nusuf/ui/pages/beneficiaries/beneficiary_details.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

class HomePage extends StatefulWidget {
  final String username;
  final String location;
  final int beneficiaryCount;
  final int projectCount;

  const HomePage({
    super.key,
    required this.username,
    required this.beneficiaryCount,
    required this.location,
    required this.projectCount,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final BeneficiaryBloc _beneficiaryBloc = BeneficiaryBloc();
  final DbHelper dbHelper = DbHelper();
  String villageName = "";
  String district = "";
  String user_name = "";
  String user_role = "";
  String _searchQuery = "";
  String sort = "firstName";
  int page = 0;
  int size = 20;
  int totalPages = 0;
  bool isInternetAvailable = false;

  @override
  void initState() {
    super.initState();
    checkConnectionAndFetch();
  }

  void getBeneficiaryData() {
    if (page + 1 < totalPages) {
      setState(() {
        page += 1;
      });
      _beneficiaryBloc.add(
        LoadBeneficiaryData(
          villageName: villageName,
          sort: sort,
          size: size,
          page: page,
        ),
      );
    } else {
      IconSnackBar.show(
        context,
        snackBarType: SnackBarType.alert,
        label: "You are on the last page",
      );
    }
  }

  void getPreviousBeneficiaryData() {
  if (page > 0) {
    setState(() {
      page -= 1;
    });
    _beneficiaryBloc.add(
      LoadBeneficiaryData(
        villageName: villageName,
        sort: sort,
        size: size,
        page: page,
      ),
    );
  }
}

  void checkConnectionAndFetch() async {
    bool isConnected = await checkInternetConnection();
    final loginResponse = await LoginStorageService.getLoginResponse();
    setState(() {
      villageName = loginResponse?.entity.community ?? "";
      district = loginResponse?.entity.district ?? "";
      user_role = loginResponse?.entity.roles.first.name ?? "";
      user_name = [
        loginResponse?.entity.firstName ?? "",
        loginResponse?.entity.lastName ?? "",
      ].where((s) => s.isNotEmpty).join(" ");
    });
    if (isConnected) {
      setState(() => isInternetAvailable = true);
      _beneficiaryBloc.add(
        LoadBeneficiaryData(
          villageName: villageName,
          sort: sort,
          size: size,
          page: page,
        ),
      );

      // showTopSnackBar(
      //   Overlay.of(context),
      //   CustomSnackBar.success(message: "You are connected to internet"),
      // );
    } else {
      setState(() => isInternetAvailable = false);

      try {
        final localBeneficiaries = await dbHelper.getAllBeneficiaries();
        _beneficiaryBloc.add(LoadBeneficiariesFromDb(localBeneficiaries));
      } catch (e) {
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
    const primaryColor = Color(0xFFB40001);
    const yellowColor = Color(0xFFFEC200);
    const searchColor = Color(0xFFF5F5F5);

    return Scaffold(
      body: BlocBuilder<BeneficiaryBloc, BeneficiaryState>(
        bloc: _beneficiaryBloc,
        builder: (context, state) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Welcome back",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(user_name, style: const TextStyle(fontSize: 16)),
                      Text(user_role, style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                  const Divider(color: Colors.grey, thickness: 1, height: 12),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.location_on, color: primaryColor),
                          const SizedBox(width: 4),
                          const Text(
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
                  const Divider(color: Colors.grey, thickness: 1, height: 12),
                  const SizedBox(height: 16),

                  /// Stats Row
                  Row(
                    children: [
                      if (state is BeneficiaryLoaded) ...[
                        _StatCard(
                          title: "Beneficiaries",
                          count: state.count,
                          color: primaryColor,
                          icon: Icons.group,
                          icon2: Icons.chevron_right_rounded,
                        ),
                        const SizedBox(width: 12),
                        _StatCard(
                          title: "Projects",
                          count: state.projectCount ?? 0,
                          color: yellowColor,
                          icon: Icons.layers,
                          icon2: Icons.chevron_right_rounded,
                        ),
                      ] else ...[
                        _StatCard(
                          title: "Beneficiaries",
                          count: 0,
                          color: primaryColor,
                          icon: Icons.group,
                          icon2: Icons.chevron_right_rounded,
                        ),
                        const SizedBox(width: 12),
                        _StatCard(
                          title: "Projects",
                          count: 0,
                          color: yellowColor,
                          icon: Icons.layers,
                          icon2: Icons.chevron_right_rounded,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 20),

                  /// Beneficiaries Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        "Beneficiaries",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "VIEW ALL",
                        style: TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  /// Search Box & List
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
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value.toLowerCase();
                            });
                          },
                          decoration: InputDecoration(
                            hintText: "Search Beneficiary",
                            suffixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            filled: true,
                            fillColor: searchColor,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (state is BeneficiaryLoading)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(12),
                              child: CircularProgressIndicator(),
                            ),
                          )
                        else if (state is BeneficiaryError)
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              state.message,
                              style: const TextStyle(color: Colors.red),
                            ),
                          )
                        else if (state is BeneficiaryLoaded)
                          Builder(
                            builder: (context) {
                              final allBeneficiaries =
                                  state.response.beneficiaries;
                              final filtered = allBeneficiaries.where((b) {
                                final fullName = "${b.firstName} ${b.lastName}"
                                    .toLowerCase();
                                final id = b.idNumber?.toLowerCase() ?? '';
                                return fullName.contains(_searchQuery) ||
                                    id.contains(_searchQuery);
                              }).toList();

                              if (filtered.isEmpty) {
                                if (user_role.toLowerCase() ==
                                    "project leader") {
                                  return const Text(
                                    "please navigate to  projects.",
                                  );
                                }
                                return const Text("No beneficiaries found.");
                              }

                              totalPages = state.response.page.totalPages;

                              return ListView.builder(
                                itemCount: filtered.length,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemBuilder: (context, index) {
                                  final b = filtered[index];
                                  return _BeneficiaryCard(
                                    name: "${b.firstName} ${b.lastName}",
                                    location: "${b.county}, ${b.district}",
                                    id: b.idNumber ?? "N/A",
                                    userid: b.id.toString() ?? "N/A",
                                  );
                                },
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (page + 1 == totalPages) {
            getPreviousBeneficiaryData();
          } else {
            getBeneficiaryData();
          }
        },
        backgroundColor: const Color(0xFFB40001),
        child: Icon(
          page + 1 == totalPages ? Icons.arrow_back : Icons.arrow_forward,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  final IconData icon;
  final IconData icon2;

  const _StatCard({
    super.key,
    required this.title,
    required this.count,
    required this.color,
    required this.icon,
    required this.icon2,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: Colors.white, size: 20),
                Text(
                  count.toString(),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(color: Colors.white)),
                Icon(icon2, color: Colors.white, size: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BeneficiaryCard extends StatelessWidget {
  final String name;
  final String location;
  final String id;
  final  String userid;
  const _BeneficiaryCard({
    super.key,
    required this.name,
    required this.userid,
    required this.location,
    required this.id,
  });

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFFB40001);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => BeneficiaryDetailPage(id,userid)),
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
              Row(
                children: [
                  Container(width: 3, height: 50, color: primaryColor),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontSize: 14)),
                      const SizedBox(height: 4),
                      Text(
                        "From $location",
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "ID",
                    style: const TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                  Text(
                    id,
                    style: const TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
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
