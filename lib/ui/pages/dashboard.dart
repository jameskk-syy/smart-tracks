import 'package:flutter/material.dart';
import 'package:nusuf/ui/pages/Enrollment/finger_enroll.dart';
import 'package:nusuf/ui/pages/beneficiaries/beneficiaries_list.dart';
import 'package:nusuf/ui/pages/home.dart';
import 'package:nusuf/ui/pages/projects/project_details.dart';
import 'package:nusuf/ui/pages/projects/projects.dart';
import 'package:nusuf/ui/pages/settings.dart';
import 'package:nusuf/ui/widgets/app_bar.dart';
import 'package:nusuf/ui/widgets/customdrawer.dart';

class DashboardPage extends StatefulWidget {
  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;
  Widget _currentPage = const SizedBox(); // default fallback

  final List<Widget> _bottomPages = [
    HomePage(
      username: 'Erick Nansubuga',
      location: 'Wakiso, Bulindo',
      beneficiaryCount: 50,
      projectCount: 10,
    ),
    BeneficiariesList(
      projectCount: 23, 
      beneficiaryCount: 50000000, 
      location: 'Wakiso, Bulindo',
      username: 'Eric',
      
    ),
    ProjectPage(
      username: 'Erick Nansubuga',
      location: 'Wakiso, Bulindo',
    ),
    SettingsPage(),
  ];

  @override
  void initState() {
    super.initState();
    _currentPage = _bottomPages[_selectedIndex];
  }

  void _onBottomTap(int index) {
    setState(() {
      _selectedIndex = index;
      _currentPage = _bottomPages[index];
    });
  }

  void _onDrawerIndexTap(int index) {
    Navigator.pop(context);
    if (index >= 0 && index < _bottomPages.length) {
      setState(() {
        _selectedIndex = index;
        _currentPage = _bottomPages[index];
      });
    }
  }

  void _onDrawerCustomPage(Widget page) {
    Navigator.pop(context);
    setState(() {
      _selectedIndex = -1; // deselect BottomNav
      _currentPage = page;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(),
      drawer: CustomDrawer(
        onItemTap: _onDrawerIndexTap,
        onPageTap: _onDrawerCustomPage,
      ),
      body: _currentPage,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex < 0 ? 0 : _selectedIndex,
        onTap: _onBottomTap,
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
