import 'package:flutter/material.dart';
import 'package:nusuf/ui/pages/finger_enroll.dart';

class EditBeneficiaryPage extends StatefulWidget {
  const EditBeneficiaryPage({super.key});

  @override
  State<EditBeneficiaryPage> createState() => _EditBeneficiaryPageState();
}

class _EditBeneficiaryPageState extends State<EditBeneficiaryPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController bodyStatusController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController householdCountController =
      TextEditingController();
  final TextEditingController ageGroupController = TextEditingController();
  final TextEditingController longitudeController = TextEditingController();
  final TextEditingController latitudeController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    const redColor = Color(0xFFB40001);
    const yellowColor = Color(0xFFFFC107);
    final cardBorderColor = redColor.withOpacity(0.3);
    final cardBackgroundColor = redColor.withOpacity(0.1);

    return Scaffold(
      backgroundColor: redColor,
      body: Column(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Row(
                    children: [
                      Icon(
                        Icons.arrow_back_ios_new_outlined,
                        color: Colors.white,
                      ),
                      SizedBox(width: 12),
                      Text(
                        "Beneficiaries",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  Row(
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Beneficiary Details",
                          style: TextStyle(
                            fontSize: 14,
                            color: redColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Icon(Icons.lock, color: redColor.withOpacity(0.8)),
                      ],
                    ),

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
                            "Kevin",
                            cardBorderColor,
                          ),
                          _infoRowWithDivider(
                            "Last Name",
                            "Ssalongo",
                            cardBorderColor,
                          ),
                          _infoRowWithDivider(
                            "Date Of Birth",
                            "13th May, 1980",
                            cardBorderColor,
                          ),
                          _infoRowWithDivider(
                            "ID Card Number",
                            "33234548",
                            cardBorderColor,
                          ),
                          _infoRow("NIN Number", "67445627"),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          "Edit Details",
                          style: TextStyle(
                            fontSize: 14,
                            color: redColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          _buildTextField(
                            "Select Body Status",
                            bodyStatusController,
                          ),
                          _buildTextField(
                            "Enter Phone Number",
                            phoneController,
                          ),
                          _buildTextField(
                            "Enter Household Count",
                            householdCountController,
                          ),
                          _buildTextField(
                            "Select Household Age Group",
                            ageGroupController,
                          ),
                          _buildTextField(
                            "Enter Longitude",
                            longitudeController,
                          ),
                          _buildTextField("Enter Latitude", latitudeController),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        // if (_formKey.currentState!.validate()) {
                          Navigator.push(context, MaterialPageRoute(builder: (context2) => const EnrollBeneficiaryPage()));
                        // }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: redColor,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text("Next", style: TextStyle(color: yellowColor)),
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
      ),
    );
  }

  Widget _buildTextField(String hint, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 14,
          ),
        ),
        // validator:
        //     (value) =>
        //         value == null || value.isEmpty
        //             ? 'This field is required'
        //             : null,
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
