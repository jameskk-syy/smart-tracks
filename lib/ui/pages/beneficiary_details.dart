import 'package:flutter/material.dart';
import 'package:nusuf/ui/pages/edit_beneficiary.dart';

class BeneficiaryDetailPage extends StatelessWidget {
  const BeneficiaryDetailPage({Key? key}) : super(key: key);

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
          // AppBar section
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

          // Main content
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
                    // Profile image
                    Container(
                      width: 105,
                      height: 156,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(
                          color: yellowColor.withOpacity(0.1),
                          width: 2,
                        ),
                        image: const DecorationImage(
                          image: AssetImage("assets/images/user.jpeg"),
                          fit: BoxFit.cover,
                          // Replace with your image path
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    const Text(
                      "Kevin Ssalongo",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.black,
                      ),
                    ),
                    const Text(
                      "Gulu County, Gulu District",
                      style: TextStyle(fontSize: 12, color: redColor),
                    ),

                    const SizedBox(height: 20),

                    // First info container (bordered only)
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
                          _infoRow("NIN Number", "674458479"),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Second info container (with background and indented dividers)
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
                            "Able Bodied",
                            cardBorderColor,
                            indent: 0,
                          ),
                          _infoRowWithDivider(
                            "Phone Number",
                            "+256 711 782 428",
                            cardBorderColor,
                            indent: 0,
                          ),
                          _infoRowWithDivider(
                            "Household Count",
                            "2",
                            cardBorderColor,
                            indent: 0,
                          ),
                          _infoRowWithDivider(
                            "Household Age Group",
                            "5 - 50 years",
                            cardBorderColor,
                            indent: 0,
                          ),
                          _infoRow("Location Data", "67445847"),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Buttons with slight corner radius
                    ElevatedButton(
                      onPressed: () {
                        // Navigate to edit beneficiary details page
                        Navigator.push(context, MaterialPageRoute(
                          builder: (context) => const EditBeneficiaryPage(),
                        ));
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
                          Icon(
                            Icons.edit,
                            color: Colors.white,
                          ),
                          Text(
                            "Edit Beneficiary Details",
                            style: TextStyle(color: yellowColor),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: yellowColor,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Icon(Icons.calendar_month, color: Colors.white),
                          Text(
                            "Record Attendance",
                            style: TextStyle(color: redColor),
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

  // Info row with optional divider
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

  // Simple label/value row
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
