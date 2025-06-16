import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      leading: const Icon(Icons.menu, color: Colors.black),
      actions: const [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Icon(Icons.notifications_none, color: Colors.black),
              SizedBox(width: 6),
              CircleAvatar(
                radius: 14,
                backgroundImage: AssetImage('assets/images/download.png'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
