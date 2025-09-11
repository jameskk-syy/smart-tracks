import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nusuf/data/Village/village.dart';
import 'package:nusuf/domain/apis/UserLocalData/user_local_data.dart';
import 'package:nusuf/domain/bloc/beneficiary/beneficiary_bloc.dart';
import 'package:nusuf/ui/pages/dashboard.dart';
import 'package:nusuf/ui/pages/onboarding/capture_image.dart';

class BeneficiaryStepperForm extends StatefulWidget {
  @override
  _BeneficiaryStepperFormState createState() => _BeneficiaryStepperFormState();
}

class _BeneficiaryStepperFormState extends State<BeneficiaryStepperForm> {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final firstNameCtrl = TextEditingController();
  final lastNameCtrl = TextEditingController();
  final idCtrl = TextEditingController();
  final ninCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final dobCtrl = TextEditingController();
  final ageCtrl = TextEditingController();
  final geoLocationCtrl = TextEditingController();
  final householdIdCtrl = TextEditingController();

  // New location controllers
  final countyCtrl = TextEditingController();
  final subCountyCtrl = TextEditingController();
  final districtCtrl = TextEditingController();
  final parishCtrl = TextEditingController();
  final regionCtrl = TextEditingController();

  // Dropdown values
  String? gender;
  String? bodyStatus;
  bool? isPrimary;
  int? selectedVillageId;
  List<Village> villageList = [];
  String community = "";

  BeneficiaryBloc _beneficiaryBloc = BeneficiaryBloc();

  InputDecoration inputDecoration(String label) =>
      InputDecoration(labelText: label, border: OutlineInputBorder());

  Widget customTextField(
    TextEditingController controller,
    String label,
    bool isRequired, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: TextFormField(
        controller: controller,
        decoration: inputDecoration(label),
        validator: (value) {
          if (isRequired && (value == null || value.trim().isEmpty)) {
            return 'Required';
          }
          return null;
        },
        keyboardType: keyboardType,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    fetchCommunityAndVillages();
  }

  void fetchCommunityAndVillages() async {
    final loginResponse = await LoginStorageService.getLoginResponse();
    if (loginResponse?.entity.roles.first.name != "Community Initiator") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context2) => DashboardPage()),
      );
    } else {
      community = loginResponse?.entity.community ?? "";
      _beneficiaryBloc.add(BeneficiaryVillages(community: community));
    }
  }

  /// Generate steps dynamically
  List<Step> getSteps() {
    final steps = [
      Step(
        title: const Text('Personal Info'),
        isActive: _currentStep >= 0,
        state: _currentStep > 0 ? StepState.complete : StepState.indexed,
        content: Column(
          children: [
            customTextField(firstNameCtrl, "First Name *", true),
            customTextField(lastNameCtrl, "Last Name *", true),
            customTextField(idCtrl, "ID Card Number", false),
            customTextField(ninCtrl, "NIN Number", false),
            customTextField(phoneCtrl, "Phone Number", false),
          ],
        ),
      ),
      Step(
        title: const Text('Demographics'),
        isActive: _currentStep >= 1,
        state: _currentStep > 1 ? StepState.complete : StepState.indexed,
        content: Column(
          children: [
            // Date of Birth
            TextFormField(
              controller: dobCtrl,
              readOnly: true,
              decoration: inputDecoration("Date of Birth *"),
              validator: (value) =>
                  value == null || value.isEmpty ? 'Required' : null,
              onTap: () async {
                DateTime? date = await showDatePicker(
                  context: context,
                  initialDate: DateTime(2000),
                  firstDate: DateTime(1900),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  dobCtrl.text = "${date.toLocal()}".split(' ')[0];
                }
              },
            ),
            const SizedBox(height: 12),

            // Gender
            DropdownButtonFormField<String>(
              decoration: inputDecoration("Gender *"),
              value: gender,
              items: [
                'Male',
                'Female',
              ].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
              onChanged: (val) => setState(() => gender = val),
              validator: (value) =>
                  value == null ? 'Please select gender' : null,
            ),
            const SizedBox(height: 12),

            // Age
            customTextField(
              ageCtrl,
              "Age *",
              true,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),

            // Is Primary Household Head Dropdown
            DropdownButtonFormField<bool>(
              decoration: inputDecoration("Is Primary Household Head? *"),
              value: isPrimary,
              items: const [
                DropdownMenuItem(value: true, child: Text("Yes")),
                DropdownMenuItem(value: false, child: Text("No")),
              ],
              onChanged: (val) {
                setState(() {
                  isPrimary = val;
                  if (_currentStep > 1) {
                    _currentStep = 1;
                  }
                });
              },
              validator: (value) =>
                  value == null ? 'Please select option' : null,
            ),

            // Show Household ID dynamically when isPrimary is false
            if (isPrimary == false) ...[
              const SizedBox(height: 12),
              customTextField(householdIdCtrl, "Household ID *", true),
            ],
          ],
        ),
      ),

      // Location step
      Step(
        title: const Text('Location'),
        isActive: _currentStep >= 2,
        state: StepState.indexed,
        content: Column(
          children: [
            // customTextField(countyCtrl, "County *", false),
            // customTextField(subCountyCtrl, "Sub-County *", false),
            // customTextField(districtCtrl, "District *", false),
            // customTextField(parishCtrl, "Parish *", false),
            // customTextField(regionCtrl, "Region *", false),
            // customTextField(geoLocationCtrl, "Geo Location", false),

            // Body Status
            DropdownButtonFormField<String>(
              decoration: inputDecoration("Body Status *"),
              value: bodyStatus,
              items: [
                'Abled',
                'Disabled',
              ].map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
              onChanged: (val) => setState(() => bodyStatus = val),
              validator: (value) =>
                  value == null ? 'Please select status' : null,
            ),
            const SizedBox(height: 20),

            // Village Dropdown from API
            BlocConsumer<BeneficiaryBloc, BeneficiaryState>(
              bloc: _beneficiaryBloc,
              listenWhen: (previous, current) =>
                  current is BeneficiaryActionState,
              buildWhen: (previous, current) =>
                  current is! BeneficiaryActionState,
              listener: (context, state) {},
              builder: (context, state) {
                if (state is BeneficiaryLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is BeneficiaryVillagesLoaded) {
                  villageList = state.response.entity;
                  return DropdownButtonFormField<int>(
                    decoration: inputDecoration("Village *"),
                    value: selectedVillageId,
                    items: villageList
                        .map(
                          (v) => DropdownMenuItem(
                            value: v.id,
                            child: Text(v.villageName),
                          ),
                        )
                        .toList(),
                    onChanged: (val) => setState(() => selectedVillageId = val),
                    validator: (value) =>
                        value == null ? 'Please select a village' : null,
                  );
                } else if (state is BeneficiaryError) {
                  return Text(state.message);
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    ];

    return steps;
  }

  void onStepContinue() {
    bool isValid = false;
    final steps = getSteps();

    switch (_currentStep) {
      case 0: // Personal Info
        isValid =
            firstNameCtrl.text.trim().isNotEmpty &&
            lastNameCtrl.text.trim().isNotEmpty;
        break;

      case 1: // Demographics
        isValid =
            dobCtrl.text.trim().isNotEmpty &&
            gender != null &&
            ageCtrl.text.trim().isNotEmpty &&
            isPrimary != null;

        if (isPrimary == false) {
          isValid = isValid && householdIdCtrl.text.trim().isNotEmpty;
        }
        break;

      case 2: // Location
        isValid =
            // countyCtrl.text.trim().isNotEmpty &&
            // subCountyCtrl.text.trim().isNotEmpty &&
            // districtCtrl.text.trim().isNotEmpty &&
            // parishCtrl.text.trim().isNotEmpty &&
            // regionCtrl.text.trim().isNotEmpty &&
            bodyStatus != null &&
            selectedVillageId != null;
        break;
    }

    if (isValid) {
      if (_currentStep < steps.length - 1) {
        setState(() => _currentStep++);
      } else {
        // Final step -> Navigate
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CaptureEnrollImagePage(
              idNumber: idCtrl.text.trim(),
              dateOfBirth:
                  DateTime.tryParse(dobCtrl.text.trim()) ?? DateTime.now(),
              firstName: firstNameCtrl.text.trim(),
              lastName: lastNameCtrl.text.trim(),
              gender: gender ?? "",
              age: int.tryParse(ageCtrl.text.trim()) ?? 0,
              bodyStatus: bodyStatus ?? '',
              villageId: selectedVillageId ?? 0,
              phoneNumber: phoneCtrl.text.trim(),
              geoLocation: geoLocationCtrl.text.trim(),
              ninNumber: ninCtrl.text.trim(),
              houseHoldCount: 0,
              householdAgeGroup: '',
              isPrimary: isPrimary ?? false,
              householdId: householdIdCtrl.text.trim(),
              county: countyCtrl.text.trim(),
              subCounty: subCountyCtrl.text.trim(),
              district: districtCtrl.text.trim(),
              parish: parishCtrl.text.trim(),
              region: regionCtrl.text.trim(),
            ),
          ),
        );
      }
    } else {
      _formKey.currentState!.validate();
    }
  }

  void onStepCancel() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Beneficiary')),
      body: Form(
        key: _formKey,
        child: Stepper(
          currentStep: _currentStep,
          steps: getSteps(),
          onStepContinue: onStepContinue,
          onStepCancel: onStepCancel,
          controlsBuilder: (context, details) {
            return Row(
              children: [
                ElevatedButton(
                  onPressed: details.onStepContinue,
                  child: Text(
                    _currentStep == getSteps().length - 1
                        ? "Capture Image"
                        : "Next",
                  ),
                ),
                const SizedBox(width: 10),
                if (_currentStep > 0)
                  OutlinedButton(
                    onPressed: details.onStepCancel,
                    child: const Text("Back"),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
