import 'package:flutter/material.dart';
import 'package:nusuf/ui/pages/auth/changePasswordPage.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryRed = Color(0xFFB40001);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              const Text(
                'Settings',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: primaryRed,
                ),
              ),
              const SizedBox(height: 16),
              const SettingsItem(title: 'Profile'),
              const SettingsItem(title: 'Change Password'),
              const SettingsItem(title: 'Help'),
            ],
          ),
        ),
      ),
    );
  }
}

class SettingsItem extends StatelessWidget {
  final String title;
  const SettingsItem({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: () {
            if (title == 'Profile') {
              // Navigate to Profile Page
             
            } else if (title == 'Change Password') {
              // Navigate to Change Password Page
              Navigator.push(context, MaterialPageRoute(builder: (context) => ChangePasswordPage()));
            } else if (title == 'Help') {
             
            }
          }, // Add navigation or action
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                ),
              ),
            ),
          ),
        ),
        const Divider(
          color: Color(0xFFB40001),
          height: 1,
          thickness: 0.4,
        ),
      ],
    );
  }
}
