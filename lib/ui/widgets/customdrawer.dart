import 'package:flutter/material.dart';
import 'package:nusuf/ui/pages/attendance/attendanceSyncScreen.dart';
import 'package:nusuf/ui/pages/attendance/attendance_list.dart';

class CustomDrawer extends StatelessWidget {
  final Function(int) onItemTap;
  final Function(Widget)? onPageTap;

  const CustomDrawer({
    Key? key,
    required this.onItemTap,
    this.onPageTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
          _buildDrawerItem(Icons.home, 'Home', onTap: () => _handleTabTap(context, 0)),
          _buildDivider(),
          _buildDrawerItem(Icons.groups, 'Beneficiaries', onTap: () => _handleTabTap(context, 1)),
          _buildDivider(),
          _buildDrawerItem(Icons.layers, 'Projects', onTap: () => _handleTabTap(context, 2)),
          _buildDivider(),
          _buildDrawerItem(Icons.sync, 'Data Sync', onTap: () {
            if (onPageTap != null) {
              onPageTap!(const Center(child: AttendanceSyncScreen()));
            }
          }),
          _buildDivider(),
          _buildDrawerItem(Icons.access_time, 'Attendance', onTap: () {
            if (onPageTap != null) {
              onPageTap!(const Center(child: AttendanceList()));
            }
          }),
          _buildDivider(),
          _buildDrawerItem(Icons.settings, 'Settings', onTap: () => _handleTabTap(context, 3)),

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
              onPressed: () {
                print("Sign Out tapped");
              },
              icon: const Icon(Icons.power_settings_new),
              label: const Text('Sign Out'),
            ),
          ),
        ],
      ),
    );
  }

  void _handleTabTap(BuildContext context, int index) {
   
    onItemTap(index);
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
