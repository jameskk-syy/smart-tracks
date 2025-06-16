import 'package:flutter/material.dart';


class ClockInOutOptions extends StatelessWidget {
  const ClockInOutOptions({super.key});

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
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Select Mode of Clocking In/Out',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: iconColor,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ModeOption(
                icon: Icons.fingerprint,
                label: 'Beneficiary\nFingerPrint\nScan',
                onTap: () {
                  Navigator.pop(context);
                  // Add navigation or logic here
                },
              ),
              _ModeOption(
                icon: Icons.face,
                label: 'Beneficiary\nFacial ID\nScan',
                onTap: () {
                  Navigator.pop(context);
                  // Add navigation or logic here
                },
              ),
              _ModeOption(
                icon: Icons.credit_card,
                label: 'Beneficiary\nID Number\nSearch',
                onTap: () {
                  Navigator.pop(context);
                  // Add navigation or logic here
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
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 48),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: iconColor, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

