import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_icon_snackbar/flutter_icon_snackbar.dart';
import 'package:nusuf/Core/Helper/db_helper.dart';
import 'package:nusuf/Core/internet%20connectivity/checkInternetConnection.dart';
import 'package:nusuf/domain/bloc/beneficiary/beneficiary_bloc.dart';
import 'package:nusuf/ui/pages/beneficiaries/beneficiary_details.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

class BeneficiariesList extends StatefulWidget {
  final String username;
  final String location;
  final int beneficiaryCount;
  final int projectCount;

  const BeneficiariesList({
    super.key,
    required this.username,
    required this.beneficiaryCount,
    required this.location,
    required this.projectCount,
  });

  @override
  State<BeneficiariesList> createState() => _BeneficiariesListState();
}

class _BeneficiariesListState extends State<BeneficiariesList> {
  final BeneficiaryBloc _beneficiaryBloc = BeneficiaryBloc();
  String _searchQuery = "";
  final DbHelper dbHelper = DbHelper();
  bool isInternetAvailable = false;
  @override
  void initState() {
    super.initState();
    checkConnectionAndFetch();
  }

  void checkConnectionAndFetch() async {
    bool isConnected = await checkInternetConnection();

    if (isConnected) {
      setState(() => isInternetAvailable = true);
      _beneficiaryBloc.add(LoadBeneficiaryData());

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
        // showTopSnackBar(
        //   Overlay.of(context),
        //   CustomSnackBar.error(message: "Failed to load offline data: $e"),
        // );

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
                    "All Beneficiaries",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Please select Beneficiary to proceed",
                    style: TextStyle(fontSize: 14),
                  ),
                  const Divider(color: Colors.grey, thickness: 1, height: 12),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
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
                        widget.location,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: Colors.grey, thickness: 1, height: 12),
                  const SizedBox(height: 16),
                  Column(
                    children: [
                      _StatCard(
                        title: "Total",
                        count: widget.projectCount,
                        color: primaryColor,
                        title2: 'Projects',
                      ),
                      const SizedBox(height: 4),
                      _StatCard(
                        title: "Total Payout to",
                        count: widget.beneficiaryCount,
                        color: yellowColor,
                        title2: 'Beneficiaries',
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
                              final allBeneficiaries = state.response.entity;
                              final filtered = allBeneficiaries.where((b) {
                                final fullName = "${b.firstName} ${b.lastName}"
                                    .toLowerCase();
                                final id = b.idNumber?.toLowerCase() ?? '';
                                return fullName.contains(_searchQuery) ||
                                    id.contains(_searchQuery);
                              }).toList();

                              if (filtered.isEmpty) {
                                return const Text("No beneficiaries found.");
                              }

                              return ListView.builder(
                                itemCount: filtered.length,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemBuilder: (context, index) {
                                  final b = filtered[index];
                                  return _BeneficiaryCard(
                                    name: "${b.firstName} ${b.lastName}",
                                    location: "${b.county}, ${b.district}",
                                    id: b.idNumber ?? 'N/A',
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
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String title2;
  final int count;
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
      margin: const EdgeInsets.only(bottom: 2),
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
                title == "Total" ? "PROJECTS" : "UGHS",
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

class _BeneficiaryCard extends StatelessWidget {
  final String name;
  final String location;
  final String id;
  const _BeneficiaryCard({
    super.key,
    required this.name,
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
          MaterialPageRoute(builder: (context) => BeneficiaryDetailPage(id)),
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
              Text(
                "ID: $id",
                style: const TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
