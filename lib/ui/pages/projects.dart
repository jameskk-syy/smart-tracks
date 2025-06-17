import 'package:flutter/material.dart';
import 'package:nusuf/ui/pages/beneficiary_details.dart';
import 'package:nusuf/ui/pages/project_details.dart';
import 'package:nusuf/ui/widgets/app_bar.dart';

class ProjectPage extends StatelessWidget {
  final String username;
  final String location;
  final int beneficiaryCount;
  final int projectCount;

  const ProjectPage({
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
      body: SafeArea(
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
              Text(
                "Please select Project to proceed",
                style: const TextStyle(fontSize: 14),
              ),
              const Divider(
                color: Colors.grey,
                thickness: 1,
                indent: 2,
                endIndent: 2,
                height: 12,
              ),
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
                    location,
                    style: const TextStyle(color: Colors.black, fontSize: 14),
                  ),
                ],
              ),
              const Divider(
                color: Colors.grey,
                thickness: 1,
                indent: 2,
                endIndent: 2,
                height: 12,
              ),
              const SizedBox(height: 16),
              Column(
                children: [
                  _StatCard(
                    title: "Total Funds",
                    count: beneficiaryCount,
                    color: primaryColor,
                    title2: 'Allocated',
                  ),
                  const SizedBox(width: 12),
                  _StatCard(
                    title: "Total Open",
                    count: projectCount,
                    color: yellowColor,
                    title2: 'Projects',
                  ),
                ],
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
                      decoration: InputDecoration(
                        hintText: "Search project",
                        suffixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        filled: true,
                        fillColor: searchColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListView.builder(
                      itemCount: 10,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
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
      width: double.infinity, // Full width
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 8), // optional spacing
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
                  fontWeight: FontWeight.w200,
                  color: Colors.white,
                ),
              ),
              Text(
                title2 == "Allocated" ? "UGHS" : title2,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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
                  fontWeight: FontWeight.w200,
                  color: Colors.white,
                ),
              ),
              Text(
                count.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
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
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ProjectDetailsPage()),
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
                  Container(width: 3, height: 50, color: Color(0xFFFEC200)),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "GULU002/2025/2026",
                        style: const TextStyle(
                          fontSize: 14,
                          color: primaryColor,
                        ),
                      ),
                      Text(
                        "Oporot Tree Planting",
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "30",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: primaryColor.withOpacity(0.8),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text("Project", style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 4),
                  Text("Beneficiaries", style: const TextStyle(fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
