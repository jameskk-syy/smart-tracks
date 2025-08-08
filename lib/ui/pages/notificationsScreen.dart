import 'package:flutter/material.dart';
import 'package:nusuf/ui/widgets/app_bar.dart';
import 'package:nusuf/ui/widgets/app_bar_custom.dart';
import 'package:nusuf/ui/widgets/customdrawer.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    const primaryRed = Color(0xFFB40001);

    return Scaffold(
      appBar: const CustomAppBar2(),
      drawer: CustomDrawer(
        onItemTap: (index) {
          if (index == 0) {
            Navigator.pushNamed(context, '/home');
          } else if (index == 1) {
            Navigator.pushNamed(context, '/beneficiaries');
          } else if (index == 2) {
            Navigator.pushNamed(context, '/projects');
          } else if (index == 3) {
            Navigator.pushNamed(context, '/settings');
          }
        },
        onPageTap: (widget) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => widget));
        },
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Notifications",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: primaryRed,
                ),
              ),
              const SizedBox(height: 16),

              // Success Card
              const NotificationCard(
                title: "Data Sync Success",
                message: "You have successfully synced data to the server.",
                backgroundColor: Color(0xFFD4EDDA),
                borderColor: Color(0xFF28A745),
                textColor: Color(0xFF28A745),
              ),

              SizedBox(height: 12),

              // Error Card
              const NotificationCard(
                title: "Data Sync Fail",
                message:
                    "There was a problem with data sync. Please try again later",
                backgroundColor: Color(0xFFF8D7DA),
                borderColor: Color(0xFFB40001),
                textColor: Color(0xFFB40001),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NotificationCard extends StatelessWidget {
  final String title;
  final String message;
  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;

  const NotificationCard({
    super.key,
    required this.title,
    required this.message,
    required this.backgroundColor,
    required this.borderColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: textColor,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 4),
          Text(message, style: const TextStyle(color: Colors.black87)),
        ],
      ),
    );
  }
}
