import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../auth/auth_provider.dart';
import '../../auth/screens/login_screen.dart';
import '../../auth/screens/profile_screen.dart';
import '../screens/admin_dashboard_screen.dart';
import '../screens/admin_products_screen.dart';
import '../screens/product_form_screen.dart';
import '../screens/users_screen.dart';

enum AdminDrawerSection { dashboard, addProduct, products, users, profile }

class AdminDrawer extends StatelessWidget {
  final AdminDrawerSection? currentSection;

  const AdminDrawer({super.key, this.currentSection});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              color: const Color(0xFF131313),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'StyleHub',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Admin Panel',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            _AdminDrawerTile(
              icon: Icons.dashboard_outlined,
              title: 'Dashboard',
              selected: currentSection == AdminDrawerSection.dashboard,
              onTap: () => _open(
                context,
                const AdminDashboardScreen(),
                AdminDrawerSection.dashboard,
              ),
            ),
            _AdminDrawerTile(
              icon: Icons.add_business_outlined,
              title: 'Add Product',
              selected: currentSection == AdminDrawerSection.addProduct,
              onTap: () => _open(
                context,
                const ProductFormScreen(),
                AdminDrawerSection.addProduct,
              ),
            ),
            _AdminDrawerTile(
              icon: Icons.storefront_outlined,
              title: 'Manage Products',
              selected: currentSection == AdminDrawerSection.products,
              onTap: () => _open(
                context,
                const AdminProductsScreen(),
                AdminDrawerSection.products,
              ),
            ),
            _AdminDrawerTile(
              icon: Icons.people_outline,
              title: 'Users',
              selected: currentSection == AdminDrawerSection.users,
              onTap: () =>
                  _open(context, const UsersScreen(), AdminDrawerSection.users),
            ),
            const Divider(height: 24),
            _AdminDrawerTile(
              icon: Icons.person_outline,
              title: 'Profile',
              selected: currentSection == AdminDrawerSection.profile,
              onTap: () => _open(
                context,
                const ProfileScreen(),
                AdminDrawerSection.profile,
              ),
            ),
            _AdminDrawerTile(
              icon: Icons.logout,
              title: 'Logout',
              onTap: () => _logout(context),
            ),
          ],
        ),
      ),
    );
  }

  void _open(
    BuildContext context,
    Widget screen,
    AdminDrawerSection destination,
  ) {
    Navigator.pop(context);
    if (currentSection == destination) return;
    if (currentSection == null) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final navigator = Navigator.of(context);
    await Provider.of<AuthProvider>(context, listen: false).logout();
    navigator.pushNamedAndRemoveUntil(LoginScreen.routeName, (route) => false);
  }
}

class _AdminDrawerTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _AdminDrawerTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      selected: selected,
      selectedTileColor: const Color(0xFFF3EBDD),
      leading: Icon(icon, color: Colors.black),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          color: Colors.black,
          fontWeight: FontWeight.w500,
        ),
      ),
      minLeadingWidth: 28,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      onTap: onTap,
    );
  }
}
