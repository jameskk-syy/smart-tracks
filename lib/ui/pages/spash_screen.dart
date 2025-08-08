import 'package:flutter/material.dart';
import 'package:nusuf/ui/pages/auth/login.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  _SplashState createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  @override
  void initState() {
    super.initState();

    Future.delayed(Duration(seconds: 5), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginPage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Container(height: 25, color: Colors.black), // Top black bar
          Container(height: 19, color: Color(0xFFFEC200)), // Second yellow bar
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Container(color: Color(0xFFB40001)), // Red background
                ),
                Center(
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white,
                    child: Image.asset(
                      'assets/images/coat.png',
                      fit: BoxFit.cover,
                      width: 60,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
