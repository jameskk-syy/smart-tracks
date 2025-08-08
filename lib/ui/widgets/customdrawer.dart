import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nusuf/domain/TokenChecker/tokenchecker.dart';
import 'package:nusuf/domain/bloc/auth/bloc/auth_bloc.dart';
import 'package:nusuf/domain/apis/UserLocalData/user_local_data.dart';
import 'package:nusuf/ui/pages/attendance/attendanceSyncScreen.dart';
import 'package:nusuf/ui/pages/attendance/attendance_list.dart';
import 'package:nusuf/ui/pages/auth/login.dart';
import 'package:nusuf/ui/pages/dashboard.dart';
import 'package:nusuf/ui/pages/onboarding/new_beneficiary.dart';
import 'package:nusuf/ui/pages/projects/projects.dart';
import 'package:nusuf/ui/pages/settings.dart';

class CustomDrawer extends StatefulWidget {
  final Function(int) onItemTap;
  final Function(Widget)? onPageTap;

  const CustomDrawer({Key? key, required this.onItemTap, this.onPageTap})
      : super(key: key);

  @override
  State<CustomDrawer> createState() => _CustomDrawerState();
}

class _CustomDrawerState extends State<CustomDrawer> {
  final AuthBloc _authBloc = AuthBloc();
  String _userRole = '';

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    final loginResponse = await LoginStorageService.getLoginResponse();
    final role = loginResponse?.entity.roles.first.name ?? "";
    setState(() {
      _userRole = role;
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
        return Drawer(
          backgroundColor: Colors.white,
          child: Column(
            children: [
              const DrawerHeader(
                decoration: BoxDecoration(color: Colors.white),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image(
                      image: AssetImage('assets/images/nusuf.png'),
                      height: 100,
                    ),
                  ],
                ),
              ),

              if (_userRole != 'Project Leader') ...[
                _buildDrawerItem(
                  Icons.home,
                  'Home',
                  onTap: () => _handleTabTap(context, 0),
                ),
                _buildDivider(),
                _buildDrawerItem(
                  Icons.groups,
                  'Beneficiaries',
                  onTap: () => _handleTabTap(context, 1),
                ),
                _buildDivider(),
                _buildDrawerItem(
                  Icons.access_time,
                  'New Beneficiary',
                  onTap: () {
                    if (widget.onPageTap != null) {
                      widget.onPageTap!(Center(child: BeneficiaryStepperForm()));
                    }
                  },
                ),
                _buildDivider(),
              ],

              if (_userRole != 'Community Initiator') ...[
                _buildDrawerItem(
                  Icons.layers,
                  'Projects',
                  onTap: (){
                    if (widget.onPageTap != null) {
                      widget.onPageTap!(const Center(child: ProjectPage(username: 'ddd', location: 'dddd')));
                    }
                  },
                ),
                _buildDivider(),
                _buildDrawerItem(
                  Icons.access_time,
                  'Attendance',
                  onTap: () {
                    if (widget.onPageTap != null) {
                      widget.onPageTap!(const Center(child: AttendanceList()));
                    }
                  },
                ),
                _buildDivider(),
              ],

              _buildDrawerItem(
                Icons.sync,
                'Data Sync',
                onTap: () {
                  if (widget.onPageTap != null) {
                    widget.onPageTap!(const Center(child: AttendanceSyncScreen()));
                  }
                },
              ),
              _buildDivider(),
              _buildDrawerItem(
                Icons.settings,
                'Settings',
                onTap: () {
                   if (widget.onPageTap != null) {
                    widget.onPageTap!(const Center(child: SettingsPage()));
                  }
                },
              ),

              const Spacer(),

              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    minimumSize: const Size.fromHeight(50),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                    elevation: 0,
                  ),
                  onPressed: () => logoutDialog(context),
                  icon: const Icon(Icons.power_settings_new),
                  label: const Text('Sign Out'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleTabTap(BuildContext context, int index) {
    widget.onItemTap(index);
  }

  void logoutDialog(BuildContext context) async {
    final _secureStorage = FlutterSecureStorage();
    final token = await _secureStorage.read(key: 'token_new');
    bool isTokenExpired = await TokenHelper(token: token).isTokenExpired();

    print("Token expired: $isTokenExpired");

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => DashboardPage()),
            ),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _authBloc.add(AuthLogoutEvent());
            },
            child: const Text('Yes'),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: ListTile(
        leading: Icon(icon, color: Colors.red),
        title: Text(title),
        onTap: onTap,
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      color: Colors.grey,
      height: 1,
      indent: 20,
      endIndent: 16,
    );
  }
}
