import 'package:flutter/material.dart';
import 'package:nusuf/ui/pages/notificationsScreen.dart';

class CustomAppBar2 extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar2({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none, color: Colors.black),
                onPressed: () {
                 Navigator.push(context, MaterialPageRoute(
                    builder: (context) => const NotificationsScreen()),
                  );
                },
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () {
                
                },
                child: const CircleAvatar(
                  radius: 14,
                  backgroundImage: AssetImage('assets/images/download.png'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

