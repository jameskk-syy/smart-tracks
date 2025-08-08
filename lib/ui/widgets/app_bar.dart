import 'package:flutter/material.dart';
import 'package:nusuf/ui/pages/notificationsScreen.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.menu, color: Colors.black),
          onPressed: () {
            Scaffold.of(context).openDrawer();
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

