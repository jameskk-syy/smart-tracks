import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nusuf/Core/internet%20connectivity/checkInternetConnection.dart';
import 'package:nusuf/domain/bloc/beneficiary/beneficiary_bloc.dart';
import 'package:nusuf/ui/pages/beneficiaries/edit_beneficiary.dart';

class BeneficiaryDetailPage extends StatefulWidget {
  final String idNumber;

  const BeneficiaryDetailPage(this.idNumber, {super.key});

  @override
  State<BeneficiaryDetailPage> createState() => _BeneficiaryDetailPageState();
}

class _BeneficiaryDetailPageState extends State<BeneficiaryDetailPage> {
  final BeneficiaryBloc _beneficiaryBloc = BeneficiaryBloc();

  @override
  void initState() {
    super.initState();
    _loadBeneficiary();
  }

  void _loadBeneficiary() async {
    final isConnected = await checkInternetConnection();
    if (isConnected) {
      _beneficiaryBloc.add(LoadSingleBeneficiary(widget.idNumber));
    } else {
      _beneficiaryBloc.add(LoadBeneficiaryOffline(widget.idNumber));
    }
  }

  @override
  Widget build(BuildContext context) {
    const redColor = Color(0xFFB40001);
    const yellowColor = Color(0xFFFFC107);
    final cardBorderColor = redColor.withOpacity(0.3);
    final cardBackgroundColor = redColor.withOpacity(0.1);

    return Scaffold(
      backgroundColor: redColor,
      body: BlocConsumer<BeneficiaryBloc, BeneficiaryState>(
        bloc: _beneficiaryBloc,
        listener: (context, state) {},
        builder: (context, state) {
          return Column(
            children: [
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 40,
                  ),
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
                      const Row(
                        children: [
                          Icon(Icons.notifications_none, color: Colors.white),
                          SizedBox(width: 12),
                          Icon(
                            Icons.account_circle_outlined,
                            color: Colors.white,
                          ),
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
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 24,
                  ),
                  child: Builder(
                    builder: (context) {
                      if (state is BeneficiaryLoading) {
                        return const Center(
                          child: Text(
                            "Loading beneficiary details...",
                            style: TextStyle(fontSize: 16),
                          ),
                        );
                      }

                      if (state is SingleBeneficiaryLoaded) {
                        final data = state.response.entity;
                        print("my  data  image  is ${data.image}");
                        return SingleChildScrollView(
                          child: Column(
                            children: [
                              _buildImage(data.image),
                              const SizedBox(height: 12),
                              Text(
                                "${data.firstName} ${data.lastName}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: Colors.black,
                                ),
                              ),
                              Text(
                                "${data.county}, ${data.district}",
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: redColor,
                                ),
                              ),
                              const SizedBox(height: 20),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.transparent,
                                  border: Border.all(color: cardBorderColor),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  children: [
                                    _infoRowWithDivider(
                                      "First Name",
                                      data.firstName,
                                      cardBorderColor,
                                    ),
                                    _infoRowWithDivider(
                                      "Last Name",
                                      data.lastName,
                                      cardBorderColor,
                                    ),
                                    _infoRowWithDivider(
                                      "Date Of Birth",
                                      data.dateOfBirth.toString(),
                                      cardBorderColor,
                                    ),
                                    _infoRowWithDivider(
                                      "ID Card Number",
                                      data.idNumber ?? "-",
                                      cardBorderColor,
                                    ),
                                    _infoRow(
                                      "NIN Number",
                                      data.ninNumber ?? "-",
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: cardBackgroundColor,
                                  border: Border.all(color: cardBorderColor),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  children: [
                                    _infoRowWithDivider(
                                      "Body Status",
                                      data.bodyStatus ?? "-",
                                      cardBorderColor,
                                    ),
                                    _infoRowWithDivider(
                                      "Phone Number",
                                      data.phoneNumber ?? "-",
                                      cardBorderColor,
                                    ),
                                    _infoRowWithDivider(
                                      "Household Count",
                                      "${data.householdCount}",
                                      cardBorderColor,
                                    ),
                                    _infoRowWithDivider(
                                      "Household Age Group",
                                      data.householdAgeGroup ?? "-",
                                      cardBorderColor,
                                    ),
                                    _infoRow(
                                      "Location Data",
                                      data.location ?? "-",
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          EditBeneficiaryPage(data: data),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: redColor,
                                  minimumSize: const Size.fromHeight(48),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: const [
                                    Icon(Icons.edit, color: Colors.white),
                                    Text(
                                      "Edit Beneficiary Details",
                                      style: TextStyle(color: yellowColor),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              //   ElevatedButton(
                              //     onPressed: () {},
                              //     style: ElevatedButton.styleFrom(
                              //       backgroundColor: yellowColor,
                              //       foregroundColor: Colors.white,
                              //       minimumSize: const Size.fromHeight(48),
                              //       shape: RoundedRectangleBorder(
                              //         borderRadius: BorderRadius.circular(6),
                              //       ),
                              //     ),
                              //     child: Row(
                              //       mainAxisAlignment:
                              //           MainAxisAlignment.spaceBetween,
                              //       children: const [
                              //         Icon(
                              //           Icons.calendar_month,
                              //           color: Colors.white,
                              //         ),
                              //         Text(
                              //           "Record Attendance",
                              //           style: TextStyle(color: redColor),
                              //         ),
                              //       ],
                              //     ),
                              //   ),
                              // ],
                            ],
                          ),
                        );
                      }

                      if (state is BeneficiaryError) {
                        return Center(child: Text(state.message));
                      }

                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildImage(String? base64Image) {
    const yellowColor = Color(0xFFFFC107);
    try {
      if (base64Image != null && base64Image.isNotEmpty) {
        final decodedBytes = base64Decode(base64Image);
        return Container(
          width: 105,
          height: 156,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50),
            border: Border.all(color: yellowColor.withOpacity(0.1), width: 2),
            image: DecorationImage(
              image: MemoryImage(decodedBytes),
              fit: BoxFit.cover,
            ),
          ),
        );
      }
    } catch (e) {
      print("Error decoding image: $e");
    }

    return Container(
      width: 105,
      height: 156,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: yellowColor.withOpacity(0.1), width: 2),
        image: const DecorationImage(
          image: AssetImage("assets/images/user.jpeg"),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _infoRowWithDivider(
    String label,
    String value,
    Color dividerColor, {
    double indent = 0,
  }) {
    return Column(
      children: [
        _infoRow(label, value),
        Divider(
          color: dividerColor,
          thickness: 1,
          indent: indent,
          endIndent: indent,
        ),
      ],
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
