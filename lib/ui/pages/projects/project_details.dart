import 'package:flutter/material.dart';
import 'package:nusuf/data/beneficiaries/beneficiary.dart';
import 'package:nusuf/ui/widgets/clock_mode.dart';

class ProjectDetailsPage extends StatefulWidget {
  final String projectId;
  final int id;
  final String location;
  final String projectName;
  final List<Beneficiary> beneficiariesList;

  const ProjectDetailsPage({
    super.key,
    required this.projectId,
    required this.id,
    required this.beneficiariesList,
    required this.location,
    required this.projectName,
  });

  @override
  State<ProjectDetailsPage> createState() => _ProjectDetailsPageState();
}

class _ProjectDetailsPageState extends State<ProjectDetailsPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Beneficiary> _filteredList = [];

  @override
  void initState() {
    super.initState();
    _filteredList = widget.beneficiariesList;
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredList = widget.beneficiariesList.where((beneficiary) {
        final fullName =
            "${beneficiary.firstName} ${beneficiary.lastName}".toLowerCase();
        final idNumber = beneficiary.idNumber.toLowerCase();
        return fullName.contains(query) || idNumber.contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showBottomSheet(BuildContext context, {String? idNumber}) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      isScrollControlled: true,
      builder: (context) => ClockInOutOptions(
        projectId: widget.id,
        idNumber: idNumber,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFFB40001);
    const yellowColor = Color(0xFFFEC200);
    const cardBackground = Color(0xFFFCECEC);

    return Scaffold(
      backgroundColor: primaryColor,
      body: Column(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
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
                        "Projects",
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 12),
                              const Text(
                                "Project Details",
                                style: TextStyle(color: Colors.grey),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.projectId.toString(),
                                style: const TextStyle(
                                  color: primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                widget.projectName,
                                style: const TextStyle(fontSize: 16),
                              ),
                              Text(
                                widget.location,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Image.asset(
                          'assets/images/group.png',
                          width: 70,
                          height: 70,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _showBottomSheet(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: const [
                                Icon(
                                  Icons.access_time,
                                  color: yellowColor,
                                  size: 30,
                                ),
                                Text(
                                  "Clock In",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _showBottomSheet(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: yellowColor,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: const [
                                Icon(
                                  Icons.access_time,
                                  color: Colors.red,
                                  size: 30,
                                ),
                                Text(
                                  "Clock Out",
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      "Project Staff",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: cardBackground,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: "Search by Name or ID",
                              suffixIcon: const Icon(Icons.search),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _filteredList.length,
                            itemBuilder: (context, index) {
                              final beneficiary = _filteredList[index];
                              return StaffCard(
                                name:
                                    "${beneficiary.firstName} ${beneficiary.lastName}",
                                location: widget.location,
                                id: beneficiary.idNumber,
                                onTap: () => _showBottomSheet(
                                  context,
                                  idNumber: beneficiary.idNumber,
                                ),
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
          ),
        ],
      ),
    );
  }
}
class StaffCard extends StatelessWidget {
  final String name;
  final String location;
  final String id;
  final VoidCallback onTap;

  const StaffCard({
    super.key,
    required this.name,
    required this.location,
    required this.id,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFFB40001);

    return GestureDetector(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(width: 3, height: 40, color: primaryColor),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 14)),
                    const SizedBox(height: 4),
                    Text("From: $location",
                        style: TextStyle(color: Colors.grey.shade600)),
                  ],
                ),
              ),
              Text("ID: $id", style: const TextStyle(color: primaryColor)),
            ],
          ),
        ),
      ),
    );
  }
}
