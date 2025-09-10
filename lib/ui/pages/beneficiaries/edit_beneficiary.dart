import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:nusuf/data/beneficiaries/beneficiarydata.dart';
import 'package:nusuf/domain/apis/UserLocalData/user_local_data.dart';
import 'package:nusuf/ui/pages/Enrollment/finger_enroll.dart';
import 'package:nusuf/ui/pages/dashboard.dart';

class EditBeneficiaryPage extends StatefulWidget {
  final BeneficiaryEntity data;
  const EditBeneficiaryPage({super.key, required this.data});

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

  final List<String> bodyStatusOptions = ['Able', 'Disabled'];
  String? selectedBodyStatus;

  @override
  void initState() {
    super.initState();
    checkPermission();
  }

  void checkPermission() async {
    final loginResponse = await LoginStorageService.getLoginResponse();
    if (loginResponse?.entity.roles.first.name.toLowerCase() != "community initiator") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context2) => DashboardPage()),
      );
    } else if (loginResponse?.entity.roles.first.name ==
        "Community Initiator") {
      _fetchLocation();
      setState(() {
        bodyStatusController.text = widget.data.bodyStatus ?? '';
        if (bodyStatusOptions.contains(widget.data.bodyStatus)) {
          selectedBodyStatus = widget.data.bodyStatus;
        } else {
          selectedBodyStatus = null;
        }

        phoneController.text = widget.data.phoneNumber ?? '';
        householdCountController.text =
            widget.data.householdCount?.toString() ?? '';
        ageGroupController.text = widget.data.householdAgeGroup ?? '';
      });
    }
  }

  Future<void> _fetchLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('Location services are disabled.');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print('Location permissions are denied');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        print('Location permissions are permanently denied');
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        latitudeController.text = position.latitude.toString();
        longitudeController.text = position.longitude.toString();
      });
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    const redColor = Color(0xFFB40001);
    const yellowColor = Color(0xFFFFC107);
    final cardBorderColor = redColor.withOpacity(0.3);

    return Scaffold(
      backgroundColor: redColor,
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
                            widget.data.firstName,
                            cardBorderColor,
                          ),
                          _infoRowWithDivider(
                            "Last Name",
                            widget.data.lastName,
                            cardBorderColor,
                          ),
                          _infoRowWithDivider(
                            "Date Of Birth",
                            widget.data.dateOfBirth ?? '',
                            cardBorderColor,
                          ),
                          _infoRowWithDivider(
                            "ID Card Number",
                            widget.data.idNumber ?? '',
                            cardBorderColor,
                          ),
                          _infoRow("NIN Number", widget.data.ninNumber ?? ''),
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
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: DropdownButtonFormField<String>(
                              value: selectedBodyStatus,
                              items: bodyStatusOptions.map((status) {
                                return DropdownMenuItem<String>(
                                  value: status,
                                  child: Text(status),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectedBodyStatus = value!;
                                  bodyStatusController.text = value;
                                });
                              },
                              decoration: InputDecoration(
                                hintText: 'Select Body Status',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 14,
                                ),
                              ),
                              validator: (value) =>
                                  value == null || value.isEmpty
                                  ? 'This field is required'
                                  : null,
                            ),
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
                            enabled: false,
                          ),
                          _buildTextField(
                            "Enter Latitude",
                            latitudeController,
                            enabled: false,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context2) => EnrollBeneficiaryPage(
                                id: widget.data.id,
                                bodyStatus: bodyStatusController.text,
                                phone: phoneController.text,
                                householdCount: householdCountController.text,
                                ninNumber:widget.data.ninNumber.toString(),
                                fullName:
                                    "${widget.data.firstName} ${widget.data.lastName}",
                                ageGroup: ageGroupController.text,
                                longitude: longitudeController.text,
                                latitude: latitudeController.text,
                              ),
                            ),
                          );
                        }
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

  Widget _buildTextField(
    String hint,
    TextEditingController controller, {
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        decoration: InputDecoration(
          hintText: hint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 14,
          ),
        ),
        validator: (value) =>
            value == null || value.isEmpty ? 'This field is required' : null,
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
