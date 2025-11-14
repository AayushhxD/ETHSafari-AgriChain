// // import 'package:flutter/material.dart';
// // import 'dart:ui';
// // import 'package:google_fonts/google_fonts.dart';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import '../../theme/colors.dart';
// // import '../../services/firebase_auth_service.dart';
// // import '../../services/shared_preferences_service.dart';
// // import '../../services/investment_service.dart';
// // import '../../services/ai_model_service.dart';
// // import '../../widgets/investment_dialog.dart';

// // class InvestorDashboard extends StatefulWidget {
// //   const InvestorDashboard({Key? key}) : super(key: key);

// //   @override
// //   State<InvestorDashboard> createState() => _InvestorDashboardState();
// // }

// // class _InvestorDashboardState extends State<InvestorDashboard>
// //     with SingleTickerProviderStateMixin {
// //   late TabController _tabController;
// //   late AnimationController _animationController;
// //   late Animation<double> _fadeAnimation;
// //   late Animation<Offset> _slideAnimation;

// //   String? _userName;
// //   String? _userId;
// //   Map<String, dynamic> _stats = {};
// //   bool _isLoadingStats = true;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _tabController = TabController(length: 5, vsync: this);

// //     _animationController = AnimationController(
// //       vsync: this,
// //       duration: const Duration(milliseconds: 1200),
// //     );

// //     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
// //       CurvedAnimation(
// //         parent: _animationController,
// //         curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
// //       ),
// //     );

// //     _slideAnimation = Tween<Offset>(
// //       begin: const Offset(0, 0.15),
// //       end: Offset.zero,
// //     ).animate(
// //       CurvedAnimation(
// //         parent: _animationController,
// //         curve: const Interval(0.0, 0.8, curve: Curves.easeOutCubic),
// //       ),
// //     );

// //     _loadUserData();
// //     _loadStats();
// //     _animationController.forward();
// //   }

// //   @override
// //   void dispose() {
// //     _tabController.dispose();
// //     _animationController.dispose();
// //     super.dispose();
// //   }

// //   Future<void> _loadUserData() async {
// //     final userData = SharedPreferencesService.getUserSessionData();
// //     setState(() {
// //       _userName = userData['name'];
// //       _userId = userData['userId'];
// //     });
// //   }

// //   Future<void> _loadStats() async {
// //     if (_userId == null) {
// //       await _loadUserData();
// //     }

// //     try {
// //       final investmentService = InvestmentService();
// //       final stats = await investmentService.getInvestorStats(_userId!);
// //       setState(() {
// //         _stats = stats;
// //         _isLoadingStats = false;
// //       });
// //     } catch (e) {
// //       setState(() => _isLoadingStats = false);
// //       print('Error loading stats: $e');
// //     }
// //   }

// //   Future<void> _logout() async {
// //     try {
// //       await FirebaseAuthService().signOut();
// //       await SharedPreferencesService.clearUserSession();
// //       if (mounted) {
// //         Navigator.pushReplacementNamed(context, '/login');
// //       }
// //     } catch (e) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(
// //           content: Row(
// //             children: [
// //               Container(
// //                 padding: const EdgeInsets.all(8),
// //                 decoration: BoxDecoration(
// //                   color: Colors.white.withOpacity(0.2),
// //                   shape: BoxShape.circle,
// //                 ),
// //                 child: const Icon(
// //                   Icons.error_outline,
// //                   color: Colors.white,
// //                   size: 20,
// //                 ),
// //               ),
// //               const SizedBox(width: 12),
// //               Expanded(child: Text('Error logging out: $e')),
// //             ],
// //           ),
// //           backgroundColor: Colors.red.shade700,
// //           behavior: SnackBarBehavior.floating,
// //           shape: RoundedRectangleBorder(
// //             borderRadius: BorderRadius.circular(15),
// //           ),
// //           margin: const EdgeInsets.all(16),
// //         ),
// //       );
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: const Color(0xFFF8F9FA),
// //       body: FadeTransition(
// //         opacity: _fadeAnimation,
// //         child: SlideTransition(
// //           position: _slideAnimation,
// //           child: Column(
// //             children: [
// //               _buildPremiumAppBar(),
// //               Expanded(child: _buildDashboardContent()),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildPremiumAppBar() {
// //     return Container(
// //       padding: const EdgeInsets.fromLTRB(24, 60, 24, 20),
// //       decoration: BoxDecoration(
// //         gradient: LinearGradient(
// //           colors: [AppColors.primaryGreen, AppColors.secondaryGreen],
// //           begin: Alignment.topLeft,
// //           end: Alignment.bottomRight,
// //         ),
// //         borderRadius: const BorderRadius.only(
// //           bottomLeft: Radius.circular(40),
// //           bottomRight: Radius.circular(40),
// //         ),
// //         boxShadow: [
// //           BoxShadow(
// //             color: AppColors.primaryGreen.withOpacity(0.3),
// //             blurRadius: 20,
// //             offset: const Offset(0, 10),
// //           ),
// //         ],
// //       ),
// //       child: Column(
// //         children: [
// //           Row(
// //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //             children: [
// //               Row(
// //                 children: [
// //                   Container(
// //                     padding: const EdgeInsets.all(12),
// //                     decoration: BoxDecoration(
// //                       color: Colors.white.withOpacity(0.2),
// //                       shape: BoxShape.circle,
// //                       border: Border.all(
// //                         color: Colors.white.withOpacity(0.3),
// //                         width: 2,
// //                       ),
// //                     ),
// //                     child: const Icon(
// //                       Icons.account_balance_wallet_rounded,
// //                       color: Colors.white,
// //                       size: 24,
// //                     ),
// //                   ),
// //                   const SizedBox(width: 12),
// //                   Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       Text(
// //                         'Investor Portal',
// //                         style: GoogleFonts.poppins(
// //                           fontSize: 12,
// //                           color: Colors.white.withOpacity(0.9),
// //                           fontWeight: FontWeight.w500,
// //                         ),
// //                       ),
// //                       Text(
// //                         _userName ?? 'Investor',
// //                         style: GoogleFonts.poppins(
// //                           fontSize: 20,
// //                           fontWeight: FontWeight.bold,
// //                           color: Colors.white,
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ],
// //               ),
// //               Row(
// //                 children: [
// //                   Container(
// //                     decoration: BoxDecoration(
// //                       color: Colors.white.withOpacity(0.2),
// //                       borderRadius: BorderRadius.circular(12),
// //                     ),
// //                     child: IconButton(
// //                       icon: const Icon(Icons.notifications_rounded, size: 22),
// //                       color: Colors.white,
// //                       onPressed: () {
// //                         ScaffoldMessenger.of(context).showSnackBar(
// //                           SnackBar(
// //                             content: const Text('No new notifications'),
// //                             backgroundColor: AppColors.primaryGreen,
// //                             behavior: SnackBarBehavior.floating,
// //                             shape: RoundedRectangleBorder(
// //                               borderRadius: BorderRadius.circular(15),
// //                             ),
// //                             margin: const EdgeInsets.all(16),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                   ),
// //                   const SizedBox(width: 8),
// //                   Container(
// //                     decoration: BoxDecoration(
// //                       color: Colors.white.withOpacity(0.2),
// //                       borderRadius: BorderRadius.circular(12),
// //                     ),
// //                     child: IconButton(
// //                       icon: const Icon(Icons.logout_rounded, size: 22),
// //                       color: Colors.white,
// //                       onPressed: _logout,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 20),
// //           Container(
// //             decoration: BoxDecoration(
// //               color: Colors.white.withOpacity(0.15),
// //               borderRadius: BorderRadius.circular(20),
// //               border: Border.all(
// //                 color: Colors.white.withOpacity(0.3),
// //                 width: 1.5,
// //               ),
// //             ),
// //             child: TabBar(
// //               controller: _tabController,
// //               isScrollable: true,
// //               indicator: BoxDecoration(
// //                 color: Colors.white.withOpacity(0.3),
// //                 borderRadius: BorderRadius.circular(18),
// //               ),
// //               labelColor: Colors.white,
// //               unselectedLabelColor: Colors.white.withOpacity(0.7),
// //               labelStyle: GoogleFonts.poppins(
// //                 fontSize: 13,
// //                 fontWeight: FontWeight.w600,
// //               ),
// //               dividerColor: Colors.transparent,
// //               tabs: const [
// //                 Tab(icon: Icon(Icons.home_rounded, size: 20), text: 'Home'),
// //                 Tab(icon: Icon(Icons.store_rounded, size: 20), text: 'Market'),
// //                 Tab(
// //                   icon: Icon(Icons.account_balance_wallet_rounded, size: 20),
// //                   text: 'Portfolio',
// //                 ),
// //                 Tab(icon: Icon(Icons.insights_rounded, size: 20), text: 'AI'),
// //                 Tab(
// //                   icon: Icon(Icons.person_rounded, size: 20),
// //                   text: 'Profile',
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildDashboardContent() {
// //     final hour = DateTime.now().hour;
// //     String greeting = 'Good Morning';
// //     if (hour >= 12 && hour < 17)
// //       greeting = 'Good Afternoon';
// //     else if (hour >= 17)
// //       greeting = 'Good Evening';

// //     return SingleChildScrollView(
// //       padding: const EdgeInsets.all(24),
// //       physics: const BouncingScrollPhysics(),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           // Greeting Card
// //           Container(
// //             padding: const EdgeInsets.all(24),
// //             decoration: BoxDecoration(
// //               gradient: LinearGradient(
// //                 colors: [Colors.blue.shade50, Colors.purple.shade50],
// //               ),
// //               borderRadius: BorderRadius.circular(20),
// //               border: Border.all(color: Colors.blue.shade100, width: 2),
// //             ),
// //             child: Row(
// //               children: [
// //                 Container(
// //                   padding: const EdgeInsets.all(16),
// //                   decoration: BoxDecoration(
// //                     gradient: LinearGradient(
// //                       colors: [Colors.blue.shade100, Colors.purple.shade100],
// //                     ),
// //                     shape: BoxShape.circle,
// //                   ),
// //                   child: const Icon(
// //                     Icons.waving_hand_rounded,
// //                     size: 32,
// //                     color: Colors.orange,
// //                   ),
// //                 ),
// //                 const SizedBox(width: 16),
// //                 Expanded(
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       Text(
// //                         greeting,
// //                         style: GoogleFonts.poppins(
// //                           fontSize: 14,
// //                           color: Colors.grey[600],
// //                           fontWeight: FontWeight.w500,
// //                         ),
// //                       ),
// //                       const SizedBox(height: 4),
// //                       Text(
// //                         _userName ?? 'Investor',
// //                         style: GoogleFonts.poppins(
// //                           fontSize: 22,
// //                           fontWeight: FontWeight.bold,
// //                           color: AppColors.darkGreen,
// //                         ),
// //                       ),
// //                       const SizedBox(height: 4),
// //                       Text(
// //                         'Ready to grow your portfolio? 🚀',
// //                         style: GoogleFonts.poppins(
// //                           fontSize: 13,
// //                           color: Colors.grey[600],
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),

// //           const SizedBox(height: 32),

// //           _buildSectionHeader(
// //             'Portfolio Overview',
// //             Icons.analytics_rounded,
// //             Colors.blue,
// //           ),
// //           const SizedBox(height: 16),

// //           _isLoadingStats
// //               ? Center(
// //                 child: CircularProgressIndicator(
// //                   valueColor: AlwaysStoppedAnimation<Color>(
// //                     AppColors.primaryGreen,
// //                   ),
// //                 ),
// //               )
// //               : Column(
// //                 children: [
// //                   Row(
// //                     children: [
// //                       _buildPremiumStatCard(
// //                         'Total Invested',
// //                         '\$${(_stats['totalInvested'] ?? 0).toStringAsFixed(0)}',
// //                         Icons.account_balance_wallet_rounded,
// //                         AppColors.primaryGreen,
// //                       ),
// //                       const SizedBox(width: 16),
// //                       _buildPremiumStatCard(
// //                         'Active Farms',
// //                         '${_stats['activeInvestments'] ?? 0}',
// //                         Icons.agriculture_rounded,
// //                         Colors.orange,
// //                       ),
// //                     ],
// //                   ),
// //                   const SizedBox(height: 16),
// //                   Row(
// //                     children: [
// //                       _buildPremiumStatCard(
// //                         'Total Returns',
// //                         '\$${(_stats['totalReturns'] ?? 0).toStringAsFixed(0)}',
// //                         Icons.trending_up_rounded,
// //                         Colors.green,
// //                       ),
// //                       const SizedBox(width: 16),
// //                       _buildPremiumStatCard(
// //                         'Investments',
// //                         '${_stats['totalInvestments'] ?? 0}',
// //                         Icons.business_center_rounded,
// //                         Colors.blue,
// //                       ),
// //                     ],
// //                   ),
// //                 ],
// //               ),

// //           const SizedBox(height: 32),

// //           _buildSectionHeader(
// //             'Quick Actions',
// //             Icons.touch_app_rounded,
// //             Colors.purple,
// //           ),
// //           const SizedBox(height: 16),

// //           // Navigation Cards
// //           Row(
// //             children: [
// //               Expanded(
// //                 child: _buildNavigationCard(
// //                   'Browse Crops',
// //                   'Explore tokenized farms',
// //                   Icons.store_rounded,
// //                   AppColors.primaryGreen,
// //                   () => Navigator.pushNamed(context, '/browse-crops'),
// //                 ),
// //               ),
// //               const SizedBox(width: 16),
// //               Expanded(
// //                 child: _buildNavigationCard(
// //                   'My Investments',
// //                   'Track your portfolio',
// //                   Icons.trending_up_rounded,
// //                   Colors.blue,
// //                   () => Navigator.pushNamed(context, '/my-investments'),
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 16),
// //           Row(
// //             children: [
// //               Expanded(
// //                 child: _buildNavigationCard(
// //                   'AI Insights',
// //                   'Market predictions',
// //                   Icons.analytics_rounded,
// //                   Colors.purple,
// //                   () => Navigator.pushNamed(context, '/investor-ai-insights'),
// //                 ),
// //               ),
// //               const SizedBox(width: 16),
// //               Expanded(
// //                 child: _buildNavigationCard(
// //                   'Transactions',
// //                   'View history',
// //                   Icons.receipt_rounded,
// //                   Colors.orange,
// //                   () => Navigator.pushNamed(context, '/transactions'),
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 16),
// //           _buildNavigationCard(
// //             'Profile',
// //             'Manage your account',
// //             Icons.person_rounded,
// //             Colors.teal,
// //             () => Navigator.pushNamed(context, '/investor-profile'),
// //             isFullWidth: true,
// //           ),

// //           const SizedBox(height: 80),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildSectionHeader(String title, IconData icon, Color color) {
// //     return Row(
// //       children: [
// //         Container(
// //           padding: const EdgeInsets.all(12),
// //           decoration: BoxDecoration(
// //             gradient: LinearGradient(
// //               colors: [color.withOpacity(0.2), color.withOpacity(0.1)],
// //             ),
// //             borderRadius: BorderRadius.circular(14),
// //           ),
// //           child: Icon(icon, size: 24, color: color),
// //         ),
// //         const SizedBox(width: 14),
// //         Text(
// //           title,
// //           style: GoogleFonts.poppins(
// //             fontSize: 20,
// //             fontWeight: FontWeight.bold,
// //             color: AppColors.darkGreen,
// //           ),
// //         ),
// //       ],
// //     );
// //   }

// //   Widget _buildPremiumStatCard(
// //     String title,
// //     String value,
// //     IconData icon,
// //     Color color,
// //   ) {
// //     return Expanded(
// //       child: Container(
// //         padding: const EdgeInsets.all(20),
// //         decoration: BoxDecoration(
// //           color: Colors.white,
// //           borderRadius: BorderRadius.circular(20),
// //           border: Border.all(color: Colors.grey.shade100, width: 2),
// //           boxShadow: [
// //             BoxShadow(
// //               color: Colors.black.withOpacity(0.04),
// //               blurRadius: 10,
// //               offset: const Offset(0, 4),
// //             ),
// //           ],
// //         ),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             Container(
// //               padding: const EdgeInsets.all(10),
// //               decoration: BoxDecoration(
// //                 gradient: LinearGradient(
// //                   colors: [color.withOpacity(0.15), color.withOpacity(0.05)],
// //                 ),
// //                 borderRadius: BorderRadius.circular(12),
// //               ),
// //               child: Icon(icon, color: color, size: 24),
// //             ),
// //             const SizedBox(height: 16),
// //             Text(
// //               value,
// //               style: GoogleFonts.poppins(
// //                 fontSize: 24,
// //                 fontWeight: FontWeight.w900,
// //                 color: color,
// //                 height: 1,
// //                 letterSpacing: -0.5,
// //               ),
// //             ),
// //             const SizedBox(height: 4),
// //             Text(
// //               title,
// //               style: GoogleFonts.poppins(
// //                 fontSize: 12,
// //                 color: Colors.grey[600],
// //                 fontWeight: FontWeight.w600,
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// Widget _buildNavigationCard(
//   String title,
//   String subtitle,
//   IconData icon,
//   Color color,
//   VoidCallback onTap, {
//   bool isFullWidth = false,
// }) {
//   return GestureDetector(
//     onTap: onTap,
//     child: Container(
//       width: isFullWidth ? double.infinity : null,
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
//         ),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: color.withOpacity(0.2), width: 1.5),
//         boxShadow: [
//           BoxShadow(
//             color: color.withOpacity(0.1),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: color.withOpacity(0.15),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(icon, size: 24, color: color),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: GoogleFonts.poppins(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                     color: AppColors.darkGreen,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   subtitle,
//                   style: GoogleFonts.poppins(
//                     fontSize: 12,
//                     color: Colors.grey[600],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Icon(Icons.arrow_forward_ios_rounded, size: 16, color: color),
//         ],
//       ),
//     ),
//   );
// }

// //   Widget _buildPremiumMarketplaceCard(
// //     String itemId,
// //     String cropName,
// //     String farmerName,
// //     double investmentGoal,
// //     double currentInvestment,
// //     double expectedROI,
// //     String description,
// //     String location,
// //   ) {
// //     final progress =
// //         investmentGoal > 0 ? currentInvestment / investmentGoal : 0.0;

// //     return Container(
// //       margin: const EdgeInsets.only(bottom: 20),
// //       padding: const EdgeInsets.all(20),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(24),
// //         border: Border.all(color: Colors.grey.shade100, width: 2),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.04),
// //             blurRadius: 10,
// //             offset: const Offset(0, 4),
// //           ),
// //         ],
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: [
// //               Container(
// //                 padding: const EdgeInsets.all(14),
// //                 decoration: BoxDecoration(
// //                   gradient: LinearGradient(
// //                     colors: [
// //                       AppColors.primaryGreen.withOpacity(0.15),
// //                       AppColors.primaryGreen.withOpacity(0.05),
// //                     ],
// //                   ),
// //                   borderRadius: BorderRadius.circular(16),
// //                 ),
// //                 child: Icon(
// //                   Icons.agriculture_rounded,
// //                   color: AppColors.primaryGreen,
// //                   size: 28,
// //                 ),
// //               ),
// //               const SizedBox(width: 16),
// //               Expanded(
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Text(
// //                       cropName,
// //                       style: GoogleFonts.poppins(
// //                         fontWeight: FontWeight.bold,
// //                         fontSize: 18,
// //                         color: AppColors.darkGreen,
// //                       ),
// //                     ),
// //                     const SizedBox(height: 4),
// //                     Row(
// //                       children: [
// //                         Icon(
// //                           Icons.person_rounded,
// //                           size: 14,
// //                           color: Colors.grey[600],
// //                         ),
// //                         const SizedBox(width: 4),
// //                         Text(
// //                           farmerName,
// //                           style: GoogleFonts.poppins(
// //                             fontSize: 13,
// //                             color: Colors.grey[600],
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //               Container(
// //                 padding: const EdgeInsets.symmetric(
// //                   horizontal: 12,
// //                   vertical: 6,
// //                 ),
// //                 decoration: BoxDecoration(
// //                   gradient: LinearGradient(
// //                     colors: [
// //                       Colors.green.withOpacity(0.15),
// //                       Colors.green.withOpacity(0.05),
// //                     ],
// //                   ),
// //                   borderRadius: BorderRadius.circular(12),
// //                 ),
// //                 child: Text(
// //                   '${expectedROI.toStringAsFixed(1)}% ROI',
// //                   style: GoogleFonts.poppins(
// //                     fontSize: 13,
// //                     fontWeight: FontWeight.bold,
// //                     color: Colors.green,
// //                   ),
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 16),
// //           Text(
// //             description,
// //             style: GoogleFonts.poppins(
// //               fontSize: 14,
// //               color: Colors.grey[700],
// //               height: 1.5,
// //             ),
// //             maxLines: 2,
// //             overflow: TextOverflow.ellipsis,
// //           ),
// //           const SizedBox(height: 12),
// //           Row(
// //             children: [
// //               Icon(
// //                 Icons.location_on_rounded,
// //                 size: 16,
// //                 color: AppColors.primaryGreen,
// //               ),
// //               const SizedBox(width: 4),
// //               Text(
// //                 location,
// //                 style: GoogleFonts.poppins(
// //                   fontSize: 12,
// //                   color: Colors.grey[600],
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 20),
// //           Column(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               Row(
// //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                 children: [
// //                   Text(
// //                     '\$${currentInvestment.toStringAsFixed(0)} / \$${investmentGoal.toStringAsFixed(0)}',
// //                     style: GoogleFonts.poppins(
// //                       fontSize: 13,
// //                       fontWeight: FontWeight.w600,
// //                       color: Colors.grey[700],
// //                     ),
// //                   ),
// //                   Text(
// //                     '${(progress * 100).toStringAsFixed(0)}% funded',
// //                     style: GoogleFonts.poppins(
// //                       fontSize: 13,
// //                       fontWeight: FontWeight.bold,
// //                       color: AppColors.primaryGreen,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //               const SizedBox(height: 8),
// //               ClipRRect(
// //                 borderRadius: BorderRadius.circular(10),
// //                 child: LinearProgressIndicator(
// //                   value: progress,
// //                   minHeight: 8,
// //                   backgroundColor: Colors.grey.shade200,
// //                   valueColor: AlwaysStoppedAnimation<Color>(
// //                     AppColors.primaryGreen,
// //                   ),
// //                 ),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 20),
// //           Container(
// //             width: double.infinity,
// //             height: 56,
// //             decoration: BoxDecoration(
// //               gradient: LinearGradient(
// //                 colors: [AppColors.primaryGreen, AppColors.secondaryGreen],
// //               ),
// //               borderRadius: BorderRadius.circular(16),
// //               boxShadow: [
// //                 BoxShadow(
// //                   color: AppColors.primaryGreen.withOpacity(0.4),
// //                   blurRadius: 20,
// //                   offset: const Offset(0, 10),
// //                 ),
// //               ],
// //             ),
// //             child: Material(
// //               color: Colors.transparent,
// //               child: InkWell(
// //                 onTap: () {
// //                   showDialog(
// //                     context: context,
// //                     builder:
// //                         (context) => InvestmentDialog(
// //                           marketplaceItemId: itemId,
// //                           cropName: cropName,
// //                           farmerName: farmerName,
// //                           investmentGoal: investmentGoal,
// //                           currentInvestment: currentInvestment,
// //                           expectedROI: expectedROI,
// //                         ),
// //                   );
// //                 },
// //                 borderRadius: BorderRadius.circular(16),
// //                 child: Center(
// //                   child: Row(
// //                     mainAxisAlignment: MainAxisAlignment.center,
// //                     children: [
// //                       const Icon(
// //                         Icons.trending_up_rounded,
// //                         color: Colors.white,
// //                         size: 22,
// //                       ),
// //                       const SizedBox(width: 8),
// //                       Text(
// //                         'Invest Now',
// //                         style: GoogleFonts.poppins(
// //                           color: Colors.white,
// //                           fontWeight: FontWeight.bold,
// //                           fontSize: 16,
// //                           letterSpacing: 0.5,
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildEmptyMarketplace() {
// //     return Center(
// //       child: Container(
// //         padding: const EdgeInsets.all(40),
// //         child: Column(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             Container(
// //               padding: const EdgeInsets.all(32),
// //               decoration: BoxDecoration(
// //                 gradient: LinearGradient(
// //                   colors: [Colors.grey[200]!, Colors.grey[100]!],
// //                 ),
// //                 shape: BoxShape.circle,
// //               ),
// //               child: Icon(
// //                 Icons.store_rounded,
// //                 size: 80,
// //                 color: Colors.grey[400],
// //               ),
// //             ),
// //             const SizedBox(height: 24),
// //             Text(
// //               'No Investments Available',
// //               style: GoogleFonts.poppins(
// //                 fontSize: 22,
// //                 fontWeight: FontWeight.bold,
// //                 color: AppColors.darkGreen,
// //               ),
// //             ),
// //             const SizedBox(height: 12),
// //             Text(
// //               'Check back later for new investment opportunities',
// //               textAlign: TextAlign.center,
// //               style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildErrorState(String message) {
// //     return Center(
// //       child: Column(
// //         mainAxisAlignment: MainAxisAlignment.center,
// //         children: [
// //           Icon(Icons.error_outline, size: 80, color: Colors.red[300]),
// //           const SizedBox(height: 16),
// //           Text(
// //             message,
// //             style: GoogleFonts.poppins(fontSize: 16, color: Colors.red),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   // Continue with other tabs using similar premium styling...
// //   // Due to character limit, I'll provide the key remaining methods

// //   Widget _buildMyInvestmentsTab() {
// //     if (_userId == null) {
// //       return Center(
// //         child: CircularProgressIndicator(
// //           valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryGreen),
// //         ),
// //       );
// //     }

// //     return DefaultTabController(
// //       length: 3,
// //       child: Column(
// //         children: [
// //           Container(
// //             margin: const EdgeInsets.all(24),
// //             decoration: BoxDecoration(
// //               color: Colors.white,
// //               borderRadius: BorderRadius.circular(16),
// //               border: Border.all(color: Colors.grey.shade100, width: 2),
// //             ),
// //             child: TabBar(
// //               indicator: BoxDecoration(
// //                 gradient: LinearGradient(
// //                   colors: [AppColors.primaryGreen, AppColors.secondaryGreen],
// //                 ),
// //                 borderRadius: BorderRadius.circular(14),
// //               ),
// //               labelColor: Colors.white,
// //               unselectedLabelColor: Colors.grey[600],
// //               labelStyle: GoogleFonts.poppins(
// //                 fontSize: 14,
// //                 fontWeight: FontWeight.w600,
// //               ),
// //               dividerColor: Colors.transparent,
// //               tabs: const [
// //                 Tab(text: 'Active'),
// //                 Tab(text: 'Completed'),
// //                 Tab(text: 'Pending'),
// //               ],
// //             ),
// //           ),
// //           Expanded(
// //             child: TabBarView(
// //               children: [
// //                 _buildInvestmentsList(InvestmentService.statusActive),
// //                 _buildInvestmentsList(InvestmentService.statusCompleted),
// //                 _buildInvestmentsList(InvestmentService.statusPending),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildInvestmentsList(String status) {
// //     return StreamBuilder<QuerySnapshot>(
// //       stream: InvestmentService().getInvestorInvestments(_userId!),
// //       builder: (context, snapshot) {
// //         if (snapshot.hasError) {
// //           return _buildErrorState('Error: ${snapshot.error}');
// //         }

// //         if (snapshot.connectionState == ConnectionState.waiting) {
// //           return Center(
// //             child: CircularProgressIndicator(
// //               valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryGreen),
// //             ),
// //           );
// //         }

// //         final investments =
// //             snapshot.data?.docs
// //                 .where(
// //                   (doc) =>
// //                       (doc.data() as Map<String, dynamic>)['status'] == status,
// //                 )
// //                 .toList() ??
// //             [];

// //         if (investments.isEmpty) {
// //           return Center(
// //             child: Column(
// //               mainAxisAlignment: MainAxisAlignment.center,
// //               children: [
// //                 Container(
// //                   padding: const EdgeInsets.all(32),
// //                   decoration: BoxDecoration(
// //                     gradient: LinearGradient(
// //                       colors: [Colors.grey[200]!, Colors.grey[100]!],
// //                     ),
// //                     shape: BoxShape.circle,
// //                   ),
// //                   child: Icon(
// //                     Icons.account_balance_wallet_outlined,
// //                     size: 80,
// //                     color: Colors.grey[400],
// //                   ),
// //                 ),
// //                 const SizedBox(height: 24),
// //                 Text(
// //                   'No $status investments',
// //                   style: GoogleFonts.poppins(
// //                     fontSize: 18,
// //                     fontWeight: FontWeight.bold,
// //                     color: AppColors.darkGreen,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           );
// //         }

// //         return ListView.builder(
// //           padding: const EdgeInsets.all(24),
// //           physics: const BouncingScrollPhysics(),
// //           itemCount: investments.length,
// //           itemBuilder: (context, index) {
// //             final investment = investments[index];
// //             final data = investment.data() as Map<String, dynamic>;

// //             return _buildPremiumInvestmentCard(
// //               data['cropId'] ?? 'Unknown',
// //               (data['amount'] as num).toDouble(),
// //               data['expectedROI']?.toDouble() ?? 0,
// //               status,
// //               (data['returns'] as num?)?.toDouble() ?? 0,
// //             );
// //           },
// //         );
// //       },
// //     );
// //   }

// //   Widget _buildPremiumInvestmentCard(
// //     String cropName,
// //     double amount,
// //     double roi,
// //     String status,
// //     double returns,
// //   ) {
// //     Color statusColor;
// //     switch (status) {
// //       case InvestmentService.statusActive:
// //         statusColor = Colors.green;
// //         break;
// //       case InvestmentService.statusCompleted:
// //         statusColor = Colors.blue;
// //         break;
// //       case InvestmentService.statusPending:
// //         statusColor = Colors.orange;
// //         break;
// //       default:
// //         statusColor = Colors.grey;
// //     }

// //     return Container(
// //       margin: const EdgeInsets.only(bottom: 16),
// //       padding: const EdgeInsets.all(20),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(20),
// //         border: Border.all(color: Colors.grey.shade100, width: 2),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.04),
// //             blurRadius: 10,
// //             offset: const Offset(0, 4),
// //           ),
// //         ],
// //       ),
// //       child: Row(
// //         children: [
// //           Container(
// //             padding: const EdgeInsets.all(14),
// //             decoration: BoxDecoration(
// //               gradient: LinearGradient(
// //                 colors: [
// //                   AppColors.primaryGreen.withOpacity(0.15),
// //                   AppColors.primaryGreen.withOpacity(0.05),
// //                 ],
// //               ),
// //               borderRadius: BorderRadius.circular(16),
// //             ),
// //             child: Icon(
// //               Icons.agriculture_rounded,
// //               color: AppColors.primaryGreen,
// //               size: 28,
// //             ),
// //           ),
// //           const SizedBox(width: 16),
// //           Expanded(
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   cropName,
// //                   style: GoogleFonts.poppins(
// //                     fontWeight: FontWeight.bold,
// //                     fontSize: 16,
// //                     color: AppColors.darkGreen,
// //                   ),
// //                 ),
// //                 const SizedBox(height: 4),
// //                 Container(
// //                   padding: const EdgeInsets.symmetric(
// //                     horizontal: 10,
// //                     vertical: 4,
// //                   ),
// //                   decoration: BoxDecoration(
// //                     color: statusColor.withOpacity(0.1),
// //                     borderRadius: BorderRadius.circular(8),
// //                   ),
// //                   child: Text(
// //                     status.toUpperCase(),
// //                     style: GoogleFonts.poppins(
// //                       fontSize: 10,
// //                       color: statusColor,
// //                       fontWeight: FontWeight.bold,
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           Column(
// //             crossAxisAlignment: CrossAxisAlignment.end,
// //             children: [
// //               Text(
// //                 '\$${amount.toStringAsFixed(0)}',
// //                 style: GoogleFonts.poppins(
// //                   fontWeight: FontWeight.w900,
// //                   fontSize: 20,
// //                   color: AppColors.primaryGreen,
// //                   letterSpacing: -0.5,
// //                 ),
// //               ),
// //               const SizedBox(height: 4),
// //               Text(
// //                 returns > 0
// //                     ? '+\$${returns.toStringAsFixed(0)}'
// //                     : '${roi.toStringAsFixed(1)}% ROI',
// //                 style: GoogleFonts.poppins(
// //                   fontSize: 12,
// //                   color: returns > 0 ? Colors.green : Colors.blue,
// //                   fontWeight: FontWeight.w600,
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildAIInsightsTab() {
// //     return FutureBuilder<String>(
// //       future: AIModelService.getInvestmentInsights(),
// //       builder: (context, snapshot) {
// //         if (snapshot.connectionState == ConnectionState.waiting) {
// //           return Center(
// //             child: CircularProgressIndicator(
// //               valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryGreen),
// //             ),
// //           );
// //         }

// //         if (snapshot.hasError) {
// //           return _buildErrorState('Error loading insights: ${snapshot.error}');
// //         }

// //         final insights =
// //             snapshot.data ?? 'No insights available at the moment.';

// //         return SingleChildScrollView(
// //           padding: const EdgeInsets.all(24),
// //           physics: const BouncingScrollPhysics(),
// //           child: Column(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               _buildSectionHeader(
// //                 'AI Investment Insights',
// //                 Icons.psychology_rounded,
// //                 Colors.purple,
// //               ),
// //               const SizedBox(height: 20),
// //               Container(
// //                 padding: const EdgeInsets.all(24),
// //                 decoration: BoxDecoration(
// //                   gradient: LinearGradient(
// //                     colors: [Colors.purple.shade50, Colors.blue.shade50],
// //                   ),
// //                   borderRadius: BorderRadius.circular(20),
// //                   border: Border.all(color: Colors.purple.shade100, width: 2),
// //                 ),
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Row(
// //                       children: [
// //                         Container(
// //                           padding: const EdgeInsets.all(12),
// //                           decoration: BoxDecoration(
// //                             gradient: LinearGradient(
// //                               colors: [
// //                                 Colors.purple.withOpacity(0.2),
// //                                 Colors.purple.withOpacity(0.1),
// //                               ],
// //                             ),
// //                             borderRadius: BorderRadius.circular(12),
// //                           ),
// //                           child: const Icon(
// //                             Icons.auto_awesome_rounded,
// //                             color: Colors.purple,
// //                             size: 24,
// //                           ),
// //                         ),
// //                         const SizedBox(width: 12),
// //                         Text(
// //                           'Smart Recommendations',
// //                           style: GoogleFonts.poppins(
// //                             fontSize: 18,
// //                             fontWeight: FontWeight.bold,
// //                             color: AppColors.darkGreen,
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                     const SizedBox(height: 16),
// //                     Text(
// //                       insights,
// //                       style: GoogleFonts.poppins(
// //                         fontSize: 15,
// //                         color: Colors.grey[700],
// //                         height: 1.6,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //               const SizedBox(height: 32),
// //               _buildSectionHeader(
// //                 'Trending Sectors',
// //                 Icons.trending_up_rounded,
// //                 Colors.orange,
// //               ),
// //               const SizedBox(height: 16),
// //               _buildPremiumInsightCard(
// //                 'Maize Farming',
// //                 '18% average ROI growth in the last quarter',
// //                 Icons.grass_rounded,
// //                 Colors.green,
// //               ),
// //               const SizedBox(height: 12),
// //               _buildPremiumInsightCard(
// //                 'Rice Cultivation',
// //                 'Stable returns with 12-15% ROI',
// //                 Icons.rice_bowl_rounded,
// //                 Colors.blue,
// //               ),
// //               const SizedBox(height: 12),
// //               _buildPremiumInsightCard(
// //                 'Organic Vegetables',
// //                 'Premium pricing with 20%+ ROI potential',
// //                 Icons.eco_rounded,
// //                 Colors.orange,
// //               ),
// //               const SizedBox(height: 80),
// //             ],
// //           ),
// //         );
// //       },
// //     );
// //   }

// //   Widget _buildPremiumInsightCard(
// //     String title,
// //     String description,
// //     IconData icon,
// //     Color color,
// //   ) {
// //     return Container(
// //       padding: const EdgeInsets.all(20),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(20),
// //         border: Border.all(color: Colors.grey.shade100, width: 2),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.04),
// //             blurRadius: 10,
// //             offset: const Offset(0, 4),
// //           ),
// //         ],
// //       ),
// //       child: Row(
// //         children: [
// //           Container(
// //             padding: const EdgeInsets.all(14),
// //             decoration: BoxDecoration(
// //               gradient: LinearGradient(
// //                 colors: [color.withOpacity(0.15), color.withOpacity(0.05)],
// //               ),
// //               borderRadius: BorderRadius.circular(16),
// //             ),
// //             child: Icon(icon, color: color, size: 28),
// //           ),
// //           const SizedBox(width: 16),
// //           Expanded(
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   title,
// //                   style: GoogleFonts.poppins(
// //                     fontWeight: FontWeight.bold,
// //                     fontSize: 16,
// //                     color: AppColors.darkGreen,
// //                   ),
// //                 ),
// //                 const SizedBox(height: 4),
// //                 Text(
// //                   description,
// //                   style: GoogleFonts.poppins(
// //                     fontSize: 13,
// //                     color: Colors.grey[600],
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           Icon(
// //             Icons.arrow_forward_ios_rounded,
// //             size: 16,
// //             color: Colors.grey[400],
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildProfileTab() {
// //     return SingleChildScrollView(
// //       padding: const EdgeInsets.all(24),
// //       physics: const BouncingScrollPhysics(),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           // Profile Header
// //           Container(
// //             padding: const EdgeInsets.all(32),
// //             decoration: BoxDecoration(
// //               gradient: LinearGradient(
// //                 colors: [
// //                   AppColors.primaryGreen.withOpacity(0.1),
// //                   AppColors.secondaryGreen.withOpacity(0.05),
// //                 ],
// //               ),
// //               borderRadius: BorderRadius.circular(24),
// //               border: Border.all(
// //                 color: AppColors.primaryGreen.withOpacity(0.2),
// //                 width: 2,
// //               ),
// //             ),
// //             child: Column(
// //               children: [
// //                 Container(
// //                   padding: const EdgeInsets.all(24),
// //                   decoration: BoxDecoration(
// //                     gradient: LinearGradient(
// //                       colors: [
// //                         AppColors.primaryGreen.withOpacity(0.2),
// //                         AppColors.primaryGreen.withOpacity(0.1),
// //                       ],
// //                     ),
// //                     shape: BoxShape.circle,
// //                   ),
// //                   child: Text(
// //                     (_userName ?? 'I')[0].toUpperCase(),
// //                     style: GoogleFonts.poppins(
// //                       fontSize: 48,
// //                       fontWeight: FontWeight.bold,
// //                       color: AppColors.primaryGreen,
// //                     ),
// //                   ),
// //                 ),
// //                 const SizedBox(height: 20),
// //                 Text(
// //                   _userName ?? 'Investor',
// //                   style: GoogleFonts.poppins(
// //                     fontSize: 24,
// //                     fontWeight: FontWeight.bold,
// //                     color: AppColors.darkGreen,
// //                   ),
// //                 ),
// //                 const SizedBox(height: 6),
// //                 Container(
// //                   padding: const EdgeInsets.symmetric(
// //                     horizontal: 16,
// //                     vertical: 6,
// //                   ),
// //                   decoration: BoxDecoration(
// //                     color: AppColors.primaryGreen.withOpacity(0.1),
// //                     borderRadius: BorderRadius.circular(12),
// //                   ),
// //                   child: Text(
// //                     'Premium Investor',
// //                     style: GoogleFonts.poppins(
// //                       fontSize: 13,
// //                       fontWeight: FontWeight.w600,
// //                       color: AppColors.primaryGreen,
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           const SizedBox(height: 32),
// //           _buildSectionHeader(
// //             'Account Settings',
// //             Icons.settings_rounded,
// //             Colors.blue,
// //           ),
// //           const SizedBox(height: 16),
// //           _buildPremiumSettingCard(
// //             'Personal Information',
// //             'Update your name, contact details',
// //             Icons.person_outline_rounded,
// //             AppColors.primaryGreen,
// //             () {
// //               ScaffoldMessenger.of(context).showSnackBar(
// //                 const SnackBar(content: Text('Edit profile coming soon!')),
// //               );
// //             },
// //           ),
// //           const SizedBox(height: 12),
// //           _buildPremiumSettingCard(
// //             'Payment Methods',
// //             'Manage bank accounts and UPI IDs',
// //             Icons.payment_rounded,
// //             Colors.blue,
// //             () {
// //               ScaffoldMessenger.of(context).showSnackBar(
// //                 const SnackBar(content: Text('Payment methods coming soon!')),
// //               );
// //             },
// //           ),
// //           const SizedBox(height: 12),
// //           _buildPremiumSettingCard(
// //             'Security Settings',
// //             'Change password, enable 2FA',
// //             Icons.security_rounded,
// //             Colors.orange,
// //             () {
// //               ScaffoldMessenger.of(context).showSnackBar(
// //                 const SnackBar(content: Text('Security settings coming soon!')),
// //               );
// //             },
// //           ),
// //           const SizedBox(height: 32),
// //           Container(
// //             width: double.infinity,
// //             height: 56,
// //             decoration: BoxDecoration(
// //               gradient: LinearGradient(
// //                 colors: [Colors.red.shade600, Colors.red.shade700],
// //               ),
// //               borderRadius: BorderRadius.circular(16),
// //               boxShadow: [
// //                 BoxShadow(
// //                   color: Colors.red.withOpacity(0.3),
// //                   blurRadius: 20,
// //                   offset: const Offset(0, 10),
// //                 ),
// //               ],
// //             ),
// //             child: Material(
// //               color: Colors.transparent,
// //               child: InkWell(
// //                 onTap: _logout,
// //                 borderRadius: BorderRadius.circular(16),
// //                 child: Row(
// //                   mainAxisAlignment: MainAxisAlignment.center,
// //                   children: [
// //                     const Icon(
// //                       Icons.logout_rounded,
// //                       color: Colors.white,
// //                       size: 22,
// //                     ),
// //                     const SizedBox(width: 8),
// //                     Text(
// //                       'Logout',
// //                       style: GoogleFonts.poppins(
// //                         color: Colors.white,
// //                         fontWeight: FontWeight.bold,
// //                         fontSize: 16,
// //                         letterSpacing: 0.5,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //           ),
// //           const SizedBox(height: 80),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildPremiumSettingCard(
// //     String title,
// //     String subtitle,
// //     IconData icon,
// //     Color color,
// //     VoidCallback onTap,
// //   ) {
// //     return Container(
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(20),
// //         border: Border.all(color: Colors.grey.shade100, width: 2),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.04),
// //             blurRadius: 10,
// //             offset: const Offset(0, 4),
// //           ),
// //         ],
// //       ),
// //       child: Material(
// //         color: Colors.transparent,
// //         child: InkWell(
// //           onTap: onTap,
// //           borderRadius: BorderRadius.circular(20),
// //           child: Padding(
// //             padding: const EdgeInsets.all(20),
// //             child: Row(
// //               children: [
// //                 Container(
// //                   padding: const EdgeInsets.all(12),
// //                   decoration: BoxDecoration(
// //                     gradient: LinearGradient(
// //                       colors: [
// //                         color.withOpacity(0.15),
// //                         color.withOpacity(0.05),
// //                       ],
// //                     ),
// //                     borderRadius: BorderRadius.circular(14),
// //                   ),
// //                   child: Icon(icon, color: color, size: 24),
// //                 ),
// //                 const SizedBox(width: 16),
// //                 Expanded(
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       Text(
// //                         title,
// //                         style: GoogleFonts.poppins(
// //                           fontWeight: FontWeight.bold,
// //                           fontSize: 15,
// //                           color: AppColors.darkGreen,
// //                         ),
// //                       ),
// //                       const SizedBox(height: 4),
// //                       Text(
// //                         subtitle,
// //                         style: GoogleFonts.poppins(
// //                           fontSize: 12,
// //                           color: Colors.grey[600],
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //                 Icon(
// //                   Icons.arrow_forward_ios_rounded,
// //                   size: 16,
// //                   color: Colors.grey[400],
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }
