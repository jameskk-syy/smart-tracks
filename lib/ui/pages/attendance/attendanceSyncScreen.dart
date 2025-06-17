import 'package:flutter/material.dart';

class AttendanceSyncScreen extends StatelessWidget {
  const AttendanceSyncScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryRed = Color(0xFFB40001);
    const yellow = Color(0xFFFEC200);
    const lightRed = Color(0xFFF8DCDC);

    return Scaffold(
      body: SafeArea(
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
                children: const [
                  Row(
                    children: [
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
                    "Gulu County",
                    style: TextStyle(fontSize: 14),
                  )
                ],
              ),
              const SizedBox(height: 12),

              // Sync Cards
              Expanded(
                child: ListView(
                  children: const [
                    SyncCard(
                      title: "Download Beneficiaries",
                      subtitle: "CURRENT: 50 Added Beneficiaries",
                      backgroundColor: primaryRed,
                      iconColor: Colors.white,
                      textColor: Colors.white,
                    ),
                    SyncCard(
                      title: "Download Projects",
                      subtitle: "CURRENT: 50 Active Projects",
                      backgroundColor: primaryRed,
                      iconColor: Colors.white,
                      textColor: Colors.white,
                    ),
                    SyncCard(
                      title: "Upload Beneficiaries",
                      subtitle: "CURRENT: 50 Updated Beneficiaries",
                      backgroundColor: yellow,
                      iconColor: Colors.black,
                      textColor: Colors.black,
                    ),
                    SyncCard(
                      title: "Upload Attendants",
                      subtitle: "CURRENT: 50 Updated Attendants",
                      backgroundColor: yellow,
                      iconColor: Colors.black,
                      textColor: Colors.black,
                    ),
                    SyncCard(
                      title: "SYNC ALL",
                      subtitle: "",
                      backgroundColor: lightRed,
                      iconColor: primaryRed,
                      textColor: Colors.black,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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

  const SyncCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.backgroundColor,
    required this.iconColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
              if (subtitle.isNotEmpty)
                const SizedBox(height: 4),
              if (subtitle.isNotEmpty)
                Text(
                  subtitle,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13,
                  ),
                ),
            ],
          ),

          // Icon
          Icon(
            Icons.cloud_upload,
            color: iconColor,
            size: 28,
          ),
        ],
      ),
    );
  }
}
