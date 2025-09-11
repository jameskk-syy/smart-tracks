import 'package:flutter/material.dart';
import 'package:nusuf/ui/pages/attendance/facial_attenadnace.dart';
import 'package:nusuf/ui/pages/attendance/fingerprint_scan.dart';
import 'package:nusuf/ui/pages/attendance/id_identification.dart';


class ClockInOutOptions extends StatelessWidget {
  final  int  projectId;
  final String? idNumber;
  final  String? id;
  const ClockInOutOptions({super.key, required this.projectId,this.idNumber,required this.id});

  @override
  Widget build(BuildContext context) {
    const iconColor = Color(0xFFB40001); // Red color used in icons and text

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Select Mode of Clocking In/Out',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ModeOption(
                icon: Icons.fingerprint,
                label: 'Beneficiary\nFingerPrint\nScan',
                onTap: () {
                 Navigator.push(context, MaterialPageRoute(builder: (context) => FingerPrintAttendance(idNumber: idNumber ?? '',projectId:projectId)));
                  // Add navigation or logic here
                },
              ),
              _ModeOption(
                icon: Icons.face,
                label: 'Beneficiary\nFacial ID\nScan',
                onTap: () {
                 Navigator.push(context, MaterialPageRoute(builder: (context) => FacialAttendance(idNumber: idNumber ?? '',projectId:projectId, id: id ?? '',)));
                  // Add navigation or logic here
                },
              ),
              _ModeOption(
                icon: Icons.credit_card,
                label: 'Beneficiary\nID Number\nSearch',
                onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => BeneficiaryIdentification(projectId: projectId.toString())));
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _ModeOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ModeOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const iconColor = Color(0xFFB40001);

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal:0, vertical: 0),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 48),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

