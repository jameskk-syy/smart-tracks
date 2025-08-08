import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nusuf/domain/bloc/auth/bloc/auth_bloc.dart';
import 'package:nusuf/ui/pages/auth/login.dart';
import 'package:nusuf/ui/pages/beneficiaries/beneficiaries_list.dart';
import 'package:nusuf/ui/pages/home.dart';
import 'package:nusuf/ui/pages/projects/projects.dart';
import 'package:nusuf/ui/pages/settings.dart';
import 'package:nusuf/ui/widgets/app_bar.dart';
import 'package:nusuf/domain/apis/UserLocalData/user_local_data.dart';
import 'package:nusuf/ui/widgets/customdrawer.dart'; // Make sure this is your correct path

class DashboardPage extends StatefulWidget {
  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> with WidgetsBindingObserver {
  int _selectedIndex = 0;
  Widget _currentPage = const SizedBox();
  final AuthBloc _authBloc = AuthBloc();

  String _userRole = "";
  List<Widget> _bottomPages = [];
  List<BottomNavigationBarItem> _navItems = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    final loginResponse = await LoginStorageService.getLoginResponse();
    final role = loginResponse?.entity.roles.first.name ?? "";
    setState(() {
      _userRole = role;
    });

    _setupNavigationForRole(role);
  }

  void _setupNavigationForRole(String role) {
    _bottomPages.clear();
    _navItems.clear();

    if (role == "Project Leader") {
      _bottomPages = [
        ProjectPage(username: 'Erick Nansubuga', location: 'Wakiso, Bulindo'),
        SettingsPage(),
      ];
      _navItems = const [
        BottomNavigationBarItem(icon: Icon(Icons.layers_outlined), label: 'Projects'),
        BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: 'Settings'),
      ];
    } else if (role == "Community Initiator") {
      _bottomPages = [
        HomePage(
          username: 'Erick Nansubuga',
          location: 'Wakiso, Bulindo',
          beneficiaryCount: 50,
          projectCount: 10,
        ),
        BeneficiariesList(
          projectCount: 0,
          beneficiaryCount: 0,
          location: 'Wakiso, Bulindo',
          username: 'Eric',
        ),
        SettingsPage(),
      ];
      _navItems = const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.groups_outlined), label: 'Beneficiaries'),
        BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: 'Settings'),
      ];
    } else {
      _bottomPages = [SettingsPage()];
      _navItems = const [
        BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: 'Settings'),
      ];
    }

    setState(() {
      _currentPage = _bottomPages[_selectedIndex];
    });
  }

  void _logoutUser() {
    _authBloc.add(AuthLogoutEvent());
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
      _selectedIndex = -1;
      _currentPage = page;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      bloc: _authBloc,
      listenWhen: (previous, current) => current is AuthActionState,
      buildWhen: (previous, current) => current is! AuthActionState,
      listener: (context, state) {
        if (state is AuthLoggedOutState || state is AuthErrorState) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => LoginPage()),
          );
        }
      },
      builder: (context, state) {
        return WillPopScope(
          onWillPop: () async {
            _logoutUser();
            return true;
          },
          child: Scaffold(
            appBar: const CustomAppBar(),
            drawer: CustomDrawer(
              onItemTap: _onDrawerIndexTap,
              onPageTap: _onDrawerCustomPage,
            ),
            body: _currentPage,
            bottomNavigationBar: _navItems.isNotEmpty
                ? BottomNavigationBar(
                    currentIndex: _selectedIndex < 0 ? 0 : _selectedIndex,
                    onTap: _onBottomTap,
                    selectedItemColor: Colors.red,
                    unselectedItemColor: Colors.black54,
                    type: BottomNavigationBarType.fixed,
                    items: _navItems,
                  )
                : null,
          ),
        );
      },
    );
  }
}
