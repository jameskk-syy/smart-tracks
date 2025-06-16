import 'package:flutter/material.dart';
import 'package:nusuf/ui/pages/beneficiary_details.dart';
import 'package:nusuf/ui/widgets/app_bar.dart';

class HomePage extends StatelessWidget {
  final String username;
  final String location;
  final int beneficiaryCount;
  final int projectCount;

  const HomePage({
    Key? key,
    required this.username,
    required this.location,
    required this.beneficiaryCount,
    required this.projectCount,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFFB40001);
    const yellowColor = Color(0xFFFEC200);
    const searchColor = Color(0xFFF5F5F5);

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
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
              Text(username, style: const TextStyle(fontSize: 16)),
              const Divider(
                color: Colors.grey, // Line color
                thickness: 1, // Line thickness
                indent: 2, // Left spacing
                endIndent: 2, // Right spacing
                height: 12, // Vertical spacing around the line
              ),

              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: primaryColor),
                      const SizedBox(width: 4),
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
                    location,
                    style: const TextStyle(color: Colors.black, fontSize: 14),
                  ),
                ],
              ),
              const Divider(
                color: Colors.grey, // Line color
                thickness: 1, // Line thickness
                indent: 2, // Left spacing
                endIndent: 2, // Right spacing
                height: 12, // Vertical spacing around the line
              ),

              const SizedBox(height: 16),
              Row(
                children: [
                  _StatCard(
                    title: "Beneficiaries",
                    count: beneficiaryCount,
                    color: primaryColor,
                    icon: Icons.group,
                    icon2: Icons.chevron_right_rounded,
                  ),
                  const SizedBox(width: 12),
                  _StatCard(
                    title: "Projects",
                    count: projectCount,
                    color: yellowColor,
                    icon: Icons.layers,
                    icon2: Icons.chevron_right_rounded,
                  ),
                ],
              ),

              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    "Beneficiaries",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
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
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(
                    0.1,
                  ), // Change this to any background you want
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  children: [
                    TextField(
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
                    // Make sure this Expanded is not used inside this Column
                    // Let parent handle scroll behavior
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 4,
                      itemBuilder: (context, index) {
                        return const _BeneficiaryCard(
                          name: "Kevin Ssalongo",
                          location: "Gulu County, Gulu District",
                          id: "67524315",
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryColor,
        onPressed: () {
          print("Add Beneficiary button pressed");
        },
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          "Add Beneficiary",
          style: TextStyle(color: Colors.white),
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
    Key? key,
    required this.title,
    required this.count,
    required this.color,
    required this.icon,
    required this.icon2,
  }) : super(key: key);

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

  const _BeneficiaryCard({
    Key? key,
    required this.name,
    required this.location,
    required this.id,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFFB40001);

    return GestureDetector(
      onTap: () {
       Navigator.push(context, MaterialPageRoute(builder: (context) => BeneficiaryDetailPage()));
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Container(width: 3, height: 50, color: primaryColor),
                      SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: const TextStyle(fontSize: 16)),
                          const SizedBox(height: 4),
                          Text(
                            "From $location",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              Text("ID: $id", style: const TextStyle(color: primaryColor)),
            ],
          ),
        ),
      ),
    );
  }
}
