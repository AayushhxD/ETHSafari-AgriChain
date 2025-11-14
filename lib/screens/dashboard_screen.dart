// // lib/screens/dashboard_screen.dart
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import '../theme/colors.dart';
// import '../widgets/custom_button.dart';
// import '../services/firebase_service.dart';

// class DashboardScreen extends StatefulWidget {
//   const DashboardScreen({Key? key}) : super(key: key);

//   @override
//   State<DashboardScreen> createState() => _DashboardScreenState();
// }

// class _DashboardScreenState extends State<DashboardScreen>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;

//   String userName = 'User';
//   String userEmail = '';
//   String walletBalance = '0.00';
//   String walletAddress = '';
//   bool isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 800),
//     );

//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
//     );

//     _animationController.forward();
//     _loadUserData();
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadUserData() async {
//     try {
//       final user = FirebaseService.getCurrentUser();
//       if (user != null) {
//         final userData = await FirebaseService.getUserData(user.uid);
//         setState(() {
//           userName = userData?['name'] ?? 'User';
//           userEmail = user.email ?? '';
//           walletAddress = userData?['walletAddress'] ?? 'Not Connected';
//           isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('Error loading user data: $e');
//       setState(() => isLoading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.beige,
//       body: SafeArea(
//         child: FadeTransition(
//           opacity: _fadeAnimation,
//           child: CustomScrollView(
//             slivers: [
//               // Custom App Bar
//               SliverAppBar(
//                 expandedHeight: 200,
//                 floating: false,
//                 pinned: true,
//                 backgroundColor: AppColors.primaryGreen,
//                 flexibleSpace: FlexibleSpaceBar(
//                   background: Container(
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                         colors: [
//                           AppColors.primaryGreen,
//                           AppColors.secondaryGreen,
//                           AppColors.lightGreen,
//                         ],
//                       ),
//                     ),
//                     child: Padding(
//                       padding: const EdgeInsets.all(24.0),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         mainAxisAlignment: MainAxisAlignment.end,
//                         children: [
//                           Row(
//                             children: [
//                               Container(
//                                 padding: const EdgeInsets.all(12),
//                                 decoration: BoxDecoration(
//                                   color: Colors.white.withOpacity(0.2),
//                                   shape: BoxShape.circle,
//                                 ),
//                                 child: const Icon(
//                                   Icons.person,
//                                   color: Colors.white,
//                                   size: 32,
//                                 ),
//                               ),
//                               const SizedBox(width: 16),
//                               Expanded(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       'Welcome back,',
//                                       style: TextStyle(
//                                         color: Colors.white.withOpacity(0.9),
//                                         fontSize: 14,
//                                       ),
//                                     ),
//                                     const SizedBox(height: 4),
//                                     Text(
//                                       userName,
//                                       style: const TextStyle(
//                                         color: Colors.white,
//                                         fontSize: 24,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//                 actions: [
//                   IconButton(
//                     icon: const Icon(Icons.notifications_outlined),
//                     onPressed: () {
//                       // TODO: Show notifications
//                     },
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.settings_outlined),
//                     onPressed: () {
//                       Navigator.pushNamed(context, '/profile');
//                     },
//                   ),
//                 ],
//               ),

//               // Content
//               SliverToBoxAdapter(
//                 child: Padding(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // Quick Stats Cards
//                       _buildQuickStatsCards(),

//                       const SizedBox(height: 24),

//                       // Wallet Card
//                       _buildWalletCard(),

//                       const SizedBox(height: 24),

//                       // Action Buttons
//                       _buildActionButtons(),

//                       const SizedBox(height: 24),

//                       // Recent Crops Section
//                       _buildSectionHeader('Your Crop Portfolio', 'See All'),

//                       const SizedBox(height: 12),

//                       // Crop List
//                       _buildCropList(),

//                       const SizedBox(height: 24),

//                       // Quick Actions
//                       _buildQuickActions(),

//                       const SizedBox(height: 80),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//       floatingActionButton: FloatingActionButton.extended(
//         onPressed: () {
//           Navigator.pushNamed(context, '/add-crop');
//         },
//         backgroundColor: AppColors.primaryGreen,
//         icon: const Icon(Icons.add),
//         label: const Text('Tokenize Crop'),
//       ),
//       bottomNavigationBar: _buildBottomNavBar(),
//     );
//   }

//   Widget _buildQuickStatsCards() {
//     return Row(
//       children: [
//         Expanded(
//           child: _buildStatCard(
//             'Total Crops',
//             '12',
//             Icons.eco,
//             Colors.green.shade100,
//             AppColors.primaryGreen,
//           ),
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: _buildStatCard(
//             'Sold',
//             '8',
//             Icons.check_circle,
//             Colors.blue.shade100,
//             Colors.blue,
//           ),
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: _buildStatCard(
//             'Revenue',
//             '₦ 50k',
//             Icons.trending_up,
//             Colors.orange.shade100,
//             Colors.orange,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildStatCard(
//     String title,
//     String value,
//     IconData icon,
//     Color bgColor,
//     Color iconColor,
//   ) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: bgColor,
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(icon, color: iconColor, size: 24),
//           const SizedBox(height: 8),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//               color: iconColor,
//             ),
//           ),
//           Text(
//             title,
//             style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildWalletCard() {
//     return Container(
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [AppColors.primaryGreen, AppColors.secondaryGreen],
//         ),
//         borderRadius: BorderRadius.circular(24),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.primaryGreen.withOpacity(0.4),
//             blurRadius: 20,
//             offset: const Offset(0, 10),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Wallet Balance',
//                 style: TextStyle(
//                   color: Colors.white.withOpacity(0.9),
//                   fontSize: 14,
//                 ),
//               ),
//               Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 12,
//                   vertical: 6,
//                 ),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Row(
//                   children: [
//                     Icon(
//                       Icons.account_balance_wallet,
//                       color: Colors.white,
//                       size: 16,
//                     ),
//                     const SizedBox(width: 4),
//                     Text(
//                       walletAddress == 'Not Connected'
//                           ? 'Connect'
//                           : 'Connected',
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 12,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           Text(
//             '₦ $walletBalance',
//             style: const TextStyle(
//               color: Colors.white,
//               fontSize: 36,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const SizedBox(height: 8),
//           if (walletAddress != 'Not Connected')
//             Row(
//               children: [
//                 Icon(
//                   Icons.check_circle,
//                   color: Colors.white.withOpacity(0.7),
//                   size: 16,
//                 ),
//                 const SizedBox(width: 4),
//                 Text(
//                   '${walletAddress.substring(0, 6)}...${walletAddress.substring(walletAddress.length - 4)}',
//                   style: TextStyle(
//                     color: Colors.white.withOpacity(0.7),
//                     fontSize: 12,
//                   ),
//                 ),
//               ],
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildActionButtons() {
//     return Row(
//       children: [
//         Expanded(
//           child: _buildActionButton('Send', Icons.send, Colors.blue, () {
//             // TODO: Implement send
//           }),
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: _buildActionButton('Receive', Icons.qr_code, Colors.green, () {
//             // TODO: Implement receive
//           }),
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: _buildActionButton(
//             'Swap',
//             Icons.swap_horiz,
//             Colors.orange,
//             () {
//               // TODO: Implement swap
//             },
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildActionButton(
//     String label,
//     IconData icon,
//     Color color,
//     VoidCallback onTap,
//   ) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.grey.shade200,
//               blurRadius: 10,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Column(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: color.withOpacity(0.1),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(icon, color: color, size: 24),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               label,
//               style: TextStyle(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.grey.shade800,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSectionHeader(String title, String actionText) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           title,
//           style: TextStyle(
//             fontSize: 20,
//             fontWeight: FontWeight.bold,
//             color: AppColors.darkText,
//           ),
//         ),
//         TextButton(
//           onPressed: () {
//             Navigator.pushNamed(context, '/marketplace');
//           },
//           child: Text(
//             actionText,
//             style: TextStyle(
//               color: AppColors.primaryGreen,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildCropList() {
//     return StreamBuilder<QuerySnapshot>(
//       stream:
//           FirebaseFirestore.instance
//               .collection('crops')
//               .where(
//                 'userId',
//                 isEqualTo: FirebaseAuth.instance.currentUser?.uid,
//               )
//               .orderBy('createdAt', descending: true)
//               .limit(5)
//               .snapshots(),
//       builder: (context, snapshot) {
//         if (snapshot.hasError) {
//           return Center(child: Text('Error: ${snapshot.error}'));
//         }

//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return Center(
//             child: CircularProgressIndicator(color: AppColors.primaryGreen),
//           );
//         }

//         final crops = snapshot.data?.docs ?? [];

//         if (crops.isEmpty) {
//           return _buildEmptyCropState();
//         }

//         return Column(
//           children:
//               crops.map((doc) {
//                 final data = doc.data() as Map<String, dynamic>;
//                 return _buildCropCard(
//                   data['name'] ?? 'Unknown Crop',
//                   data['cropType'] ?? 'N/A',
//                   data['quantity'] ?? '0',
//                   data['price']?.toString() ?? '0',
//                   data['status'] ?? 'Pending',
//                   data['imageUrl'],
//                 );
//               }).toList(),
//         );
//       },
//     );
//   }

//   Widget _buildEmptyCropState() {
//     return Container(
//       padding: const EdgeInsets.all(32),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Column(
//         children: [
//           Icon(Icons.eco, size: 64, color: Colors.grey.shade300),
//           const SizedBox(height: 16),
//           Text(
//             'No crops yet',
//             style: TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//               color: Colors.grey.shade600,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             'Start by tokenizing your first crop',
//             style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
//           ),
//           const SizedBox(height: 24),
//           ElevatedButton.icon(
//             onPressed: () {
//               Navigator.pushNamed(context, '/add-crop');
//             },
//             icon: const Icon(Icons.add),
//             label: const Text('Add Crop'),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: AppColors.primaryGreen,
//               padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildCropCard(
//     String name,
//     String type,
//     String quantity,
//     String price,
//     String status,
//     String? imageUrl,
//   ) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.shade200,
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           // Crop Image
//           Container(
//             width: 70,
//             height: 70,
//             decoration: BoxDecoration(
//               color: AppColors.primaryGreen.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(12),
//               image:
//                   imageUrl != null
//                       ? DecorationImage(
//                         image: NetworkImage(imageUrl),
//                         fit: BoxFit.cover,
//                       )
//                       : null,
//             ),
//             child:
//                 imageUrl == null
//                     ? Icon(Icons.eco, color: AppColors.primaryGreen, size: 32)
//                     : null,
//           ),
//           const SizedBox(width: 16),
//           // Crop Details
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   name,
//                   style: const TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                     color: AppColors.darkText,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   '$type • $quantity kg',
//                   style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
//                 ),
//                 const SizedBox(height: 8),
//                 Row(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 8,
//                         vertical: 4,
//                       ),
//                       decoration: BoxDecoration(
//                         color: _getStatusColor(status).withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Text(
//                         status,
//                         style: TextStyle(
//                           fontSize: 12,
//                           fontWeight: FontWeight.w600,
//                           color: _getStatusColor(status),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//           // Price
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.end,
//             children: [
//               Text(
//                 '₦ $price',
//                 style: TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                   color: AppColors.primaryGreen,
//                 ),
//               ),
//               const SizedBox(height: 4),
//               Icon(
//                 Icons.arrow_forward_ios,
//                 size: 16,
//                 color: Colors.grey.shade400,
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Color _getStatusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'tokenized':
//         return Colors.green;
//       case 'pending':
//         return Colors.orange;
//       case 'sold':
//         return Colors.blue;
//       default:
//         return Colors.grey;
//     }
//   }

//   Widget _buildQuickActions() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Quick Actions',
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//             color: AppColors.darkText,
//           ),
//         ),
//         const SizedBox(height: 12),
//         _buildQuickActionTile(
//           'Browse Marketplace',
//           'Explore tokenized crops',
//           Icons.store,
//           () => Navigator.pushNamed(context, '/marketplace'),
//         ),
//         _buildQuickActionTile(
//           'AI Insights',
//           'Get smart recommendations',
//           Icons.lightbulb,
//           () => Navigator.pushNamed(context, '/ai-insights'),
//         ),
//         _buildQuickActionTile(
//           'My Profile',
//           'View and edit your profile',
//           Icons.person,
//           () => Navigator.pushNamed(context, '/profile'),
//         ),
//       ],
//     );
//   }

//   Widget _buildQuickActionTile(
//     String title,
//     String subtitle,
//     IconData icon,
//     VoidCallback onTap,
//   ) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       child: Material(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         child: InkWell(
//           borderRadius: BorderRadius.circular(16),
//           onTap: onTap,
//           child: Padding(
//             padding: const EdgeInsets.all(16),
//             child: Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: AppColors.primaryGreen.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Icon(icon, color: AppColors.primaryGreen, size: 24),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         title,
//                         style: const TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w600,
//                           color: AppColors.darkText,
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         subtitle,
//                         style: TextStyle(
//                           fontSize: 14,
//                           color: Colors.grey.shade600,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Icon(
//                   Icons.arrow_forward_ios,
//                   size: 16,
//                   color: Colors.grey.shade400,
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildBottomNavBar() {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.shade300,
//             blurRadius: 10,
//             offset: const Offset(0, -5),
//           ),
//         ],
//       ),
//       child: BottomNavigationBar(
//         currentIndex: 0,
//         selectedItemColor: AppColors.primaryGreen,
//         unselectedItemColor: Colors.grey,
//         type: BottomNavigationBarType.fixed,
//         elevation: 0,
//         backgroundColor: Colors.transparent,
//         items: const [
//           BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
//           BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Market'),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.add_circle_outline),
//             label: 'Add',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.lightbulb_outline),
//             label: 'Insights',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.person_outline),
//             label: 'Profile',
//           ),
//         ],
//         onTap: (index) {
//           switch (index) {
//             case 0:
//               // Already on home
//               break;
//             case 1:
//               Navigator.pushNamed(context, '/marketplace');
//               break;
//             case 2:
//               Navigator.pushNamed(context, '/add-crop');
//               break;
//             case 3:
//               Navigator.pushNamed(context, '/ai-insights');
//               break;
//             case 4:
//               Navigator.pushNamed(context, '/profile');
//               break;
//           }
//         },
//       ),
//     );
//   }
// }
