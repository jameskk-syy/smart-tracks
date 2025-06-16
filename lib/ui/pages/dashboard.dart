import 'package:flutter/material.dart';
import 'package:nusuf/ui/pages/attendance/facial_attenadnace.dart';
import 'package:nusuf/ui/pages/attendance/fingerprint_scan.dart';
import 'package:nusuf/ui/pages/attendance/id_identification.dart';
import 'package:nusuf/ui/pages/home.dart';
import 'package:nusuf/ui/pages/projects.dart';
import 'package:nusuf/ui/widgets/app_bar.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    HomePage(
      username: 'Erick Nansubuga',
      location: 'Gulu County',
      beneficiaryCount: 50,
      projectCount: 10,
    ),
    Center(child: Text('Beneficiaries Page')),
    ProjectPage(
      username: 'Erick Nansubuga',
      location: 'Gulu County',
      beneficiaryCount: 50_000_000,
      projectCount: 23,),
     BeneficiaryIdentification()

  ];

  final List<String> _titles = [
    'Dashboard',
    'Beneficiaries',
    'Projects',
    'Settings',
  ];

  void _onTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onTap,
        selectedItemColor: Colors.red,
        unselectedItemColor: Colors.black54,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.groups_outlined),
            label: 'Beneficiaries',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.layers_outlined),
            label: 'Projects',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

class DashboardWelcomeWidget extends StatelessWidget {
  const DashboardWelcomeWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Welcome to Dashboard',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }
}
