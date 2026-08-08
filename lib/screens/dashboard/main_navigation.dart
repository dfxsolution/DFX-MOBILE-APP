import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../../theme/jros_colors.dart';
import '../calculators/calculator_screen.dart';
import '../profile/profile_screen.dart';
import '../schemes/schemes_list_screen.dart';
import '../shop/catalogue_screen.dart';
import 'home_screen.dart';

// ============================================================================
// 7. MAIN CUSTOMER NAVIGATION
// ============================================================================
class MainCustomerNavigation extends StatefulWidget {
  final UserModel user;
  const MainCustomerNavigation({super.key, required this.user});

  @override
  State<MainCustomerNavigation> createState() => _MainCustomerNavigationState();
}

class _MainCustomerNavigationState extends State<MainCustomerNavigation> {
  int _currentIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      CustomerHomeScreen(user: widget.user),
      const SchemesListScreen(),
      const CatalogueScreen(),
      const CalculatorScreen(),
      ProfileScreen(user: widget.user),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
                color: JROSColors.ink.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, -4)),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          selectedItemColor: JROSColors.gold,
          unselectedItemColor: JROSColors.inkSoft,
          backgroundColor: JROSColors.paper,
          type: BottomNavigationBarType.fixed,
          selectedFontSize: 10,
          unselectedFontSize: 10,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home_rounded),
                label: 'Home'),
            BottomNavigationBarItem(
                icon: Icon(Icons.workspace_premium_outlined),
                activeIcon: Icon(Icons.workspace_premium_rounded),
                label: 'Schemes'),
            BottomNavigationBarItem(
                icon: Icon(Icons.storefront_outlined),
                activeIcon: Icon(Icons.storefront_rounded),
                label: 'Shop'),
            BottomNavigationBarItem(
                icon: Icon(Icons.calculate_outlined),
                activeIcon: Icon(Icons.calculate_rounded),
                label: 'Calculator'),
            BottomNavigationBarItem(
                icon: Icon(Icons.person_outline_rounded),
                activeIcon: Icon(Icons.person_rounded),
                label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
