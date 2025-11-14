import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../services/hive_service.dart';
import '../models/user.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({Key? key}) : super(key: key);

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  String? _selectedRole;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _selectRole(String role) async {
    setState(() {
      _selectedRole = role;
    });

    // Create user with selected role
    final user = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'Demo User', // This would come from wallet/auth
      email: 'demo@agrichain.com',
      role: role,
      walletAddress:
          '0x742d35Cc6634C0532925a3b844Bc454e4438f44e', // Mock address
    );

    // Save user to Hive
    await HiveService.saveUser(user);
    await HiveService.saveCurrentUser(user);

    // Initialize dummy data
    await HiveService.initializeDummyData();

    // Navigate to appropriate dashboard
    if (mounted) {
      switch (role) {
        case 'farmer':
          Navigator.pushReplacementNamed(context, '/farmer_dashboard');
          break;
        case 'investor':
          Navigator.pushReplacementNamed(context, '/marketplace');
          break;
        case 'admin':
          Navigator.pushReplacementNamed(context, '/admin_panel');
          break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.beige,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                const SizedBox(height: 60),
                // Header
                Text(
                  'Welcome to AgriChain',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryGreen,
                    fontFamily: 'Poppins',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Choose your role to get started',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.darkGreen.withOpacity(0.7),
                    fontFamily: 'Poppins',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 60),

                // Role Selection Cards
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildRoleCard(
                        'farmer',
                        '🌾 Farmer',
                        'Tokenize your crops and access AI-powered farming insights',
                        Icons.agriculture,
                      ),
                      const SizedBox(height: 24),
                      _buildRoleCard(
                        'investor',
                        '💰 Investor',
                        'Invest in tokenized crops and track your portfolio performance',
                        Icons.trending_up,
                      ),
                      const SizedBox(height: 24),
                      _buildRoleCard(
                        'admin',
                        '⚙️ Admin',
                        'Manage users, monitor platform analytics, and oversee operations',
                        Icons.admin_panel_settings,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard(
    String role,
    String title,
    String description,
    IconData icon,
  ) {
    final isSelected = _selectedRole == role;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color:
            isSelected ? AppColors.primaryGreen.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? AppColors.primaryGreen : AppColors.lightGreen,
          width: isSelected ? 2 : 1,
        ),
        boxShadow:
            isSelected
                ? [
                  BoxShadow(
                    color: AppColors.primaryGreen.withOpacity(0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
                : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _selectRole(role),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 30, color: AppColors.primaryGreen),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkGreen,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.darkGreen.withOpacity(0.7),
                          fontFamily: 'Poppins',
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(
                    Icons.check_circle,
                    color: AppColors.primaryGreen,
                    size: 24,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
