import 'package:flutter/material.dart';

import 'package:flutter/material.dart';

class AttendanceList extends StatelessWidget {
  const AttendanceList({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFFB40001);
    

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top section (non-scrollable)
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
                  const Divider(color: Colors.grey, thickness: 1, height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Row(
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
                      SizedBox(width: 6),
                      Text("Makerere University", style: TextStyle(fontSize: 14)),
                    ],
                  ),
                  const Divider(color: Colors.grey, thickness: 1, height: 12),
                  const SizedBox(height: 6),
                ],
              ),
            ),

            // Scrollable ListView
            Expanded(
              child: ListView.builder(
                itemCount: 20,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemBuilder: (context, index) {
                  return const AttendanceCard(
                    id: "67524315",
                    name: "Kevin Ssalongo",
                    clockIn: "08:30AM",
                    clockOut: "05:30PM",
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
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
              Text(
                "ID: $id",
                style: const TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                ),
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
                    "CLOCK IN: ",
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
                    "CLOCK OUT: ",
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
