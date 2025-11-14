import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart'; // Import GNav
import '../screens/farmer/farmer_dashboard.dart';
import '../screens/farmer/marketplace_screen.dart';
import '../screens/farmer/ai_insights_screen.dart';
import '../screens/farmer/profile_screen.dart';
import '../theme/colors.dart';

class BottomNavigation extends StatefulWidget {
  final int initialIndex;

  const BottomNavigation({Key? key, this.initialIndex = 0}) : super(key: key);

  @override
  _BottomNavigationState createState() => _BottomNavigationState();
}

class _BottomNavigationState extends State<BottomNavigation> {
  late int _selectedIndex;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _screens = [
      const FarmerDashboard(),
      const MarketplaceScreen(),
      const AIInsightsScreen(),
      const ProfileScreen(),
    ];
  }

  // Your existing tap handler works perfectly!
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),

      //
      // --- THIS IS THE UPDATED PART ---
      //
      bottomNavigationBar: Container(
        // Add a subtle shadow and background color
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(blurRadius: 20, color: Colors.black.withOpacity(.1)),
          ],
        ),
        // SafeArea ensures the nav bar doesn't get hidden by system UI
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 8),
            child: GNav(
              // Ripple effect color
              rippleColor: AppColors.primaryGreen.withOpacity(0.2),
              // Hover effect color
              hoverColor: AppColors.primaryGreen.withOpacity(0.1),
              // The "gap" between icon and text
              gap: 8,
              // The color of the active icon and text
              activeColor: Colors.white,
              // Icon size
              iconSize: 24,
              // Padding for each button
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              // Animation duration
              duration: const Duration(milliseconds: 400),
              // The background color of the active "pill"
              tabBackgroundColor: AppColors.primaryGreen,
              // Color of unselected icons and text
              color: Colors.grey[600],
              // List of GButton tabs
              tabs: const [
                GButton(icon: Icons.home_outlined, text: 'Home'),
                GButton(icon: Icons.store_outlined, text: 'Market'),
                GButton(icon: Icons.analytics_outlined, text: 'Insights'),
                GButton(icon: Icons.person_outline, text: 'Profile'),
              ],
              selectedIndex: _selectedIndex,
              onTabChange: _onItemTapped, // This calls your method
            ),
          ),
        ),
      ),
    );
  }
}
