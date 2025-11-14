// lib/main.dart
import 'package:agri_chain/screens/investor/investor_dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'services/firebase_options.dart';
import 'services/security_service.dart';
import 'services/shared_preferences_service.dart';
import 'theme/colors.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/wallet_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/farmer/add_crop_screen.dart';
import 'screens/farmer/marketplace_screen.dart';
import 'screens/farmer/my_crops_screen.dart';
import 'screens/farmer/farmer_dashboard.dart';
import 'screens/earnings_screen.dart';
import 'screens/farmer/farmer_wallet_dashboard.dart';
import 'screens/investor/browse_crops_screen.dart';
import 'screens/investor/investment_detail_screen.dart';
import 'screens/investor/my_investments_screen.dart';
import 'screens/investor/ai_insights_screen.dart';
import 'screens/investor/transactions_screen.dart';
import 'screens/investor/investor_profile_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/view_farmers_screen.dart';
import 'screens/admin/view_investors_screen.dart';
import 'screens/admin/approve_crops_screen.dart';
import 'screens/admin/view_investments_screen.dart';
import 'screens/admin/ai_analytics_screen.dart';
import 'screens/admin/system_reports_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize security service first
  await SecurityService.initialize();

  // Initialize SharedPreferences
  await SharedPreferencesService.init();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('✅ Firebase initialized successfully');
  } catch (e) {
    print('❌ Firebase initialization error: $e');
  }

  // Initialize SharedPreferences
  await SharedPreferencesService.init();
  print('✅ SharedPreferences initialized successfully');

  runApp(const AgriChainApp());
}

class AgriChainApp extends StatelessWidget {
  const AgriChainApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgriChainAI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.primaryGreen,
        scaffoldBackgroundColor: AppColors.beige,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryGreen),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/wallet': (context) => const WalletScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/add-crop': (context) => const AddCropScreen(),
        '/marketplace': (context) => const MarketplaceScreen(),
        '/earnings': (context) => const EarningsScreen(),
        '/my-crops': (context) => const MyCropsScreen(),
        '/farmer-dashboard': (context) => const FarmerDashboard(),
        '/farmer-wallet': (context) => const FarmerWalletDashboard(),
        '/investor-dashboard': (context) => const InvestorDashboard(),
        '/browse-crops': (context) => const BrowseCropsScreen(),
        '/investment-detail':
            (context) => InvestmentDetailScreen(
              cropId: ModalRoute.of(context)!.settings.arguments as String,
            ),
        '/my-investments': (context) => const MyInvestmentsScreen(),
        '/investor-ai-insights': (context) => const AIInsightsScreen(),
        '/transactions': (context) => const TransactionsScreen(),
        '/investor-profile': (context) => const InvestorProfileScreen(),
        '/admin-dashboard': (context) => const AdminDashboardScreen(),
        '/admin/view-farmers': (context) => const ViewFarmersScreen(),
        '/admin/view-investors': (context) => const ViewInvestorsScreen(),
        '/admin/approve-crops': (context) => const ApproveCropsScreen(),
        '/admin/view-investments': (context) => const ViewInvestmentsScreen(),
        '/admin/analytics': (context) => const AIAnalyticsScreen(),
        '/admin/reports': (context) => const SystemReportsScreen(),
      },
    );
  }
}

// Placeholder Dashboard Widget
class PlaceholderDashboard extends StatelessWidget {
  final String title;

  const PlaceholderDashboard({Key? key, required this.title}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.construction, size: 80, color: AppColors.primaryGreen),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Coming Soon!',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed:
                  () => Navigator.pushReplacementNamed(context, '/login'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
              child: const Text(
                'Logout',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
