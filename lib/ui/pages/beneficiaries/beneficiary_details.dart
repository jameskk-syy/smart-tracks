import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nusuf/Core/internet%20connectivity/checkInternetConnection.dart';
import 'package:nusuf/data/beneficiaries/beneficiarydata.dart';
import 'package:nusuf/domain/bloc/beneficiary/beneficiary_bloc.dart';
import 'package:nusuf/data/beneficiaries/beneficiary.dart';
import 'package:nusuf/ui/pages/beneficiaries/edit_beneficiary.dart';

class BeneficiaryDetailPage extends StatefulWidget {
  final String idNumber;
  final String userid;

  const BeneficiaryDetailPage(this.idNumber, this.userid, {super.key});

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
      print("Internet connected, loading online data ${widget.idNumber}");
      _beneficiaryBloc.add(
        LoadSingleBeneficiary(widget.idNumber, widget.userid),
      );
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
              // ==== HEADER ====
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

              // ==== BODY ====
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
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (state is SingleBeneficiaryLoadeds) {
                        final data =
                            state.response.entity; // Single beneficiary
                        final altList = state.response2.entity
                            .map((e) => Beneficiary.fromJson(
                                e as Map<String, dynamic>))
                            .toList();

                        return SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // ==== ALTERNATE BENEFICIARIES ====
                              if (altList.isNotEmpty) ...[
                                ExpansionPanelList.radio(
                                  expandedHeaderPadding: EdgeInsets.zero,
                                  elevation: 1,
                                  children: altList.asMap().entries.map<ExpansionPanelRadio>((
                                    entry,
                                  ) {
                                    final index = entry.key;
                                    final beneficiary = entry.value;

                                    return ExpansionPanelRadio(
                                      value:
                                          "${beneficiary.id}_$index", // ✅ Unique value
                                      headerBuilder: (context, isExpanded) {
                                        return ListTile(
                                          title: Text(
                                            "${beneficiary.firstName} ${beneficiary.lastName}",
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          subtitle: Text(
                                            "ID: ${beneficiary.idNumber}",
                                            style: const TextStyle(
                                              color: Colors.black54,
                                            ),
                                          ),
                                        );
                                      },
                                      body: Padding(
                                        padding: const EdgeInsets.all(12.0),
                                        child: Align(
                                          alignment: Alignment.centerRight,
                                          child: ElevatedButton.icon(
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      EditBeneficiaryPage(
                                                        data: BeneficiaryEntity(
                                                          id: beneficiary.id,
                                                          firstName: beneficiary
                                                              .firstName,
                                                          lastName: beneficiary
                                                              .lastName,
                                                          idNumber: beneficiary
                                                              .idNumber,
                                                          image:
                                                              beneficiary.image,
                                                          bodyStatus:
                                                              beneficiary
                                                                  .bodyStatus,
                                                          phoneNumber:
                                                              beneficiary
                                                                  .phoneNumber,
                                                          noOfHouseHoldMembers:
                                                              beneficiary
                                                                  .noOfHouseHoldMembers,
                                                          householdAgeGroup:
                                                              beneficiary
                                                                  .ageGroup
                                                                  ?.toString() ??
                                                              "-",
                                                          village: beneficiary
                                                              .village,
                                                          county: beneficiary
                                                              .county,
                                                          district: beneficiary
                                                              .district,
                                                          gender: '',
                                                          age: beneficiary.age,
                                                          subCounty: beneficiary
                                                              .county,
                                                          parish: beneficiary
                                                              .parish,
                                                          region: beneficiary
                                                              .region,
                                                        ),
                                                      ),
                                                ),
                                              );
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: redColor,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                            ),
                                            icon: const Icon(
                                              Icons.edit,
                                              color: yellowColor,
                                            ),
                                            label: const Text(
                                              "Update",
                                              style: TextStyle(
                                                color: yellowColor,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 20),
                              ] else ...[
                                // ==== MESSAGE WHEN NO ALTERNATE BENEFICIARIES ====
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      "No alternate beneficiaries available",
                                      style: TextStyle(
                                        color: Colors.black54,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                              ],

                              // ==== ORIGINAL UI (IMAGE + NAME + LOCATION CENTERED) ====
                              Center(child: _buildImage(data.image)),
                              const SizedBox(height: 12),
                              Center(
                                child: Text(
                                  "${data.firstName} ${data.lastName}",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              Center(
                                child: Text(
                                  "${data.county}, ${data.district}",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: redColor,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),

                              // ---- First Card ----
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
                                      "-",
                                      cardBorderColor,
                                    ),
                                    _infoRowWithDivider(
                                      "ID Card Number",
                                      data.idNumber,
                                      cardBorderColor,
                                    ),
                                    _infoRow("NIN Number", "-"),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),

                              // ---- Second Card ----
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
                                      data.bodyStatus,
                                      cardBorderColor,
                                    ),
                                    _infoRowWithDivider(
                                      "Phone Number",
                                      data.phoneNumber ?? "-",
                                      cardBorderColor,
                                    ),
                                    _infoRowWithDivider(
                                      "Household Count",
                                      "${data.noOfHouseHoldMembers ?? 0}",
                                      cardBorderColor,
                                    ),
                                    _infoRowWithDivider(
                                      "Household Age Group",
                                      "${data.householdAgeGroup ?? 0}",
                                      cardBorderColor,
                                    ),
                                    _infoRow("Location Data", data.village),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),

                              // ---- Edit Beneficiary Button ----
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
                                child: const Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Icon(Icons.edit, color: Colors.white),
                                    Text(
                                      "Edit Beneficiary Details",
                                      style: TextStyle(color: yellowColor),
                                    ),
                                  ],
                                ),
                              ),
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

  // === Build Image ===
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

  // === Row with Divider ===
  Widget _infoRowWithDivider(String label, String value, Color dividerColor) {
    return Column(
      children: [
        _infoRow(label, value),
        Divider(color: dividerColor, thickness: 1),
      ],
    );
  }

  // === Info Row ===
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
