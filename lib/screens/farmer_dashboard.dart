// import 'package:flutter/material.dart';
// import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
// import '../theme/colors.dart';
// import '../widgets/custom_button.dart';

// class FarmerDashboard extends StatelessWidget {
//   const FarmerDashboard({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.beige,
//       appBar: AppBar(
//         title: const Text('Farmer Dashboard'),
//         backgroundColor: AppColors.primaryGreen,
//         foregroundColor: Colors.white,
//         elevation: 0,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.store),
//             onPressed: () {
//               Navigator.of(context).pushNamed('/marketplace');
//             },
//           ),
//         ],
//       ),
//       // We use a ListView to allow all content to scroll,
//       // including the header and stats.
//       body: AnimationLimiter(
//         child: ListView(
//           padding: const EdgeInsets.all(0),
//           children: AnimationConfiguration.toStaggeredList(
//             duration: const Duration(milliseconds: 375),
//             childAnimationBuilder:
//                 (widget) => SlideAnimation(
//                   verticalOffset: 50.0,
//                   child: FadeInAnimation(child: widget),
//                 ),
//             children: [
//               // --- Header ---
//               _buildWelcomeHeader(),

//               // --- Stats Section ---
//               _buildStatsSection(),

//               // --- Primary Action Button ---
//               Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: CustomButton(
//                   text: 'Add New Crop Batch',
//                   onPressed: () {
//                     Navigator.of(context).pushNamed('/add-crop');
//                   },
//                 ),
//               ),

//               // --- Crop List Header ---
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16.0),
//                 child: Text(
//                   'Your Active Batches',
//                   style: Theme.of(
//                     context,
//                   ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
//                 ),
//               ),
//               const SizedBox(height: 10),

//               // --- Animated Crop List ---
//               // This is a placeholder. You would build this from your actual data.
//               _buildCropCard(
//                 context,
//                 imagePath: 'assets/images/maize.jpg',
//                 title: 'Maize Batch #1',
//                 status: 'Tokenized',
//                 progress: 0.8,
//                 progressText: '80% Funded',
//               ),
//               _buildCropCard(
//                 context,
//                 imagePath: 'assets/images/wheat.jpg', // Add a wheat image
//                 title: 'Wheat Batch #4',
//                 status: 'Growing',
//                 progress: 0.3,
//                 progressText: '30% Grown',
//               ),
//               _buildCropCard(
//                 context,
//                 imagePath: 'assets/images/soy.jpg', // Add a soy image
//                 title: 'Soybean Batch #2',
//                 status: 'Harvested',
//                 progress: 1.0,
//                 progressText: 'Ready for Market',
//               ),
//               const SizedBox(height: 20),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   /// A simple welcome header.
//   Widget _buildWelcomeHeader() {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Welcome,',
//             style: TextStyle(
//               fontSize: 28,
//               fontWeight: FontWeight.w300,
//               color: Colors.grey[700],
//             ),
//           ),
//           const Text(
//             'Farmer Name', // TODO: Replace with dynamic user name
//             style: TextStyle(
//               fontSize: 34,
//               fontWeight: FontWeight.bold,
//               color: AppColors.primaryGreen,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   /// Builds the horizontal list of stat cards.
//   Widget _buildStatsSection() {
//     // Placeholder data
//     final stats = [
//       {'icon': Icons.eco, 'label': 'Active Crops', 'value': '3'},
//       {'icon': Icons.storefront, 'label': 'For Sale', 'value': '1'},
//       {'icon': Icons.paid, 'label': 'Total Earned', 'value': '\$1.5k'},
//     ];

//     return Container(
//       height: 120,
//       child: ListView.builder(
//         scrollDirection: Axis.horizontal,
//         padding: const EdgeInsets.symmetric(horizontal: 12.0),
//         itemCount: stats.length,
//         itemBuilder: (context, index) {
//           final stat = stats[index];
//           return _buildStatCard(
//             stat['icon'] as IconData,
//             stat['label'] as String,
//             stat['value'] as String,
//           );
//         },
//       ),
//     );
//   }

//   /// A single stat card.
//   Widget _buildStatCard(IconData icon, String label, String value) {
//     return Container(
//       width: 130,
//       margin: const EdgeInsets.symmetric(horizontal: 4.0),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(12.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisAlignment: MainAxisAlignment.spaceAround,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: AppColors.primaryGreen.withOpacity(0.1),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(icon, color: AppColors.primaryGreen, size: 24),
//             ),
//             Text(
//               value,
//               style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//             ),
//             Text(
//               label,
//               style: TextStyle(fontSize: 14, color: Colors.grey[600]),
//               overflow: TextOverflow.ellipsis,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   /// Builds the new, redesigned crop card.
//   Widget _buildCropCard(
//     BuildContext context, {
//     required String imagePath,
//     required String title,
//     required String status,
//     required double progress,
//     required String progressText,
//   }) {
//     return Card(
//       margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//       elevation: 4,
//       shadowColor: Colors.black.withOpacity(0.1),
//       clipBehavior: Clip.antiAlias, // Important for rounded image corners
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // --- Image and Status Chip ---
//           Stack(
//             children: [
//               Image.asset(
//                 imagePath,
//                 height: 180,
//                 width: double.infinity,
//                 fit: BoxFit.cover,
//                 // Simple error builder
//                 errorBuilder: (context, error, stackTrace) {
//                   return Container(
//                     height: 180,
//                     color: Colors.grey[200],
//                     child: Icon(Icons.broken_image, color: Colors.grey[400]),
//                   );
//                 },
//               ),
//               Positioned(top: 12, right: 12, child: _buildStatusChip(status)),
//             ],
//           ),
//           // --- Info Section ---
//           Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: const TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 // --- Progress Bar ---
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       'Progress: $progressText',
//                       style: TextStyle(fontSize: 14, color: Colors.grey[700]),
//                     ),
//                     Text(
//                       '${(progress * 100).toInt()}%',
//                       style: TextStyle(
//                         fontSize: 14,
//                         color: AppColors.primaryGreen,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 6),
//                 ClipRRect(
//                   borderRadius: BorderRadius.circular(10),
//                   child: LinearProgressIndicator(
//                     value: progress,
//                     backgroundColor: AppColors.beige,
//                     color: AppColors.primaryGreen,
//                     minHeight: 10,
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 // --- Action Button ---
//                 Align(
//                   alignment: Alignment.centerRight,
//                   child: TextButton(
//                     onPressed: () {
//                       // TODO: Navigate to crop details
//                     },
//                     child: const Text(
//                       'View Details >',
//                       style: TextStyle(
//                         color: AppColors.primaryGreen,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   /// Helper to style the status chip based on text.
//   Widget _buildStatusChip(String status) {
//     Color chipColor;
//     switch (status.toLowerCase()) {
//       case 'tokenized':
//         chipColor = Colors.blue;
//         break;
//       case 'growing':
//         chipColor = Colors.orange;
//         break;
//       case 'harvested':
//         chipColor = AppColors.primaryGreen;
//         break;
//       default:
//         chipColor = Colors.grey;
//     }

//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//       decoration: BoxDecoration(
//         color: chipColor,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: chipColor.withOpacity(0.3),
//             blurRadius: 6,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Text(
//         status,
//         style: const TextStyle(
//           color: Colors.white,
//           fontWeight: FontWeight.bold,
//           fontSize: 12,
//         ),
//       ),
//     );
//   }
// }
