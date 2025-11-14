// // lib/screens/farmer/add_crop_screen.dart

// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import '../../theme/colors.dart';
// import '../../services/shared_preferences_service.dart';

// class AddCropScreen extends StatefulWidget {
//   const AddCropScreen({Key? key}) : super(key: key);

//   @override
//   State<AddCropScreen> createState() => _AddCropScreenState();
// }

// class _AddCropScreenState extends State<AddCropScreen>
//     with SingleTickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _cropNameController = TextEditingController();
//   final TextEditingController _landSizeController = TextEditingController();
//   final TextEditingController _yieldController = TextEditingController();
//   final TextEditingController _locationController = TextEditingController();
//   DateTime? _plantingDate;
//   DateTime? _harvestDate;
//   bool _isLoading = false;
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1200),
//     );

//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
//       ),
//     );

//     _slideAnimation = Tween<Offset>(
//       begin: const Offset(0, 0.15),
//       end: Offset.zero,
//     ).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.0, 0.8, curve: Curves.easeOutCubic),
//       ),
//     );

//     _animationController.forward();
//   }

//   @override
//   void dispose() {
//     _cropNameController.dispose();
//     _landSizeController.dispose();
//     _yieldController.dispose();
//     _locationController.dispose();
//     _animationController.dispose();
//     super.dispose();
//   }

//   Future<void> _saveCrop() async {
//     if (!_formKey.currentState!.validate()) return;

//     if (_plantingDate == null || _harvestDate == null) {
//       _showError('Please select planting and harvest dates');
//       return;
//     }

//     if (_harvestDate!.isBefore(_plantingDate!)) {
//       _showError('Harvest date must be after planting date');
//       return;
//     }

//     setState(() => _isLoading = true);

//     try {
//       final userId = SharedPreferencesService.getUserId();
//       await FirebaseFirestore.instance.collection('crops').add({
//         'farmerId': userId,
//         'cropName': _cropNameController.text.trim(),
//         'landSize': _landSizeController.text.trim(),
//         'expectedYield': _yieldController.text.trim(),
//         'location': _locationController.text.trim(),
//         'plantingDate': Timestamp.fromDate(_plantingDate!),
//         'harvestDate': Timestamp.fromDate(_harvestDate!),
//         'status': 'Planted',
//         'createdAt': FieldValue.serverTimestamp(),
//       });

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.2),
//                     shape: BoxShape.circle,
//                   ),
//                   child: const Icon(Icons.check, color: Colors.white, size: 20),
//                 ),
//                 const SizedBox(width: 16),
//                 const Expanded(
//                   child: Text(
//                     'Crop added successfully! 🌾',
//                     style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
//                   ),
//                 ),
//               ],
//             ),
//             backgroundColor: AppColors.primaryGreen,
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(16),
//             ),
//             margin: const EdgeInsets.all(20),
//             duration: const Duration(seconds: 3),
//             elevation: 8,
//           ),
//         );
//         Navigator.pop(context);
//       }
//     } catch (e) {
//       _showError('Error adding crop: $e');
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }

//   void _showError(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.2),
//                 shape: BoxShape.circle,
//               ),
//               child: const Icon(Icons.error_outline, color: Colors.white, size: 20),
//             ),
//             const SizedBox(width: 16),
//             Expanded(
//               child: Text(message, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
//             ),
//           ],
//         ),
//         backgroundColor: Colors.red.shade600,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         margin: const EdgeInsets.all(20),
//         elevation: 8,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8F9FA),
//       extendBodyBehindAppBar: true,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         title: Text(
//           'Add New Crop',
//           style: GoogleFonts.poppins(
//             fontWeight: FontWeight.w700,
//             fontSize: 22,
//             color: Colors.white,
//           ),
//         ),
//         centerTitle: true,
//         leading: Container(
//           margin: const EdgeInsets.all(8),
//           decoration: BoxDecoration(
//             color: Colors.white.withOpacity(0.2),
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: IconButton(
//             icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
//             color: Colors.white,
//             onPressed: () => Navigator.pop(context),
//           ),
//         ),
//         flexibleSpace: Container(
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: [AppColors.primaryGreen, AppColors.secondaryGreen],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),
//       ),
//       body: FadeTransition(
//         opacity: _fadeAnimation,
//         child: SlideTransition(
//           position: _slideAnimation,
//           child: Column(
//             children: [
//               // Hero Header
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.fromLTRB(24, 120, 24, 32),
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: [AppColors.primaryGreen, AppColors.secondaryGreen],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   ),
//                   borderRadius: const BorderRadius.only(
//                     bottomLeft: Radius.circular(40),
//                     bottomRight: Radius.circular(40),
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: AppColors.primaryGreen.withOpacity(0.3),
//                       blurRadius: 20,
//                       offset: const Offset(0, 10),
//                     ),
//                   ],
//                 ),
//                 child: Column(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(20),
//                       decoration: BoxDecoration(
//                         color: Colors.white.withOpacity(0.2),
//                         shape: BoxShape.circle,
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.1),
//                             blurRadius: 20,
//                             spreadRadius: 5,
//                           ),
//                         ],
//                       ),
//                       child: const Icon(
//                         Icons.agriculture_rounded,
//                         size: 48,
//                         color: Colors.white,
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     Text(
//                       'New Crop Entry',
//                       style: GoogleFonts.poppins(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white,
//                       ),
//                     ),
//                     const SizedBox(height: 6),
//                     Text(
//                       'Fill in the details below to get started',
//                       style: GoogleFonts.poppins(
//                         fontSize: 14,
//                         color: Colors.white.withOpacity(0.9),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
              
//               // Form Content
//               Expanded(
//                 child: SingleChildScrollView(
//                   physics: const BouncingScrollPhysics(),
//                   padding: const EdgeInsets.all(24),
//                   child: Form(
//                     key: _formKey,
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         _buildSectionHeader('Crop Information', Icons.grass_rounded, Colors.green),
//                         const SizedBox(height: 20),
//                         _buildTextField(
//                           controller: _cropNameController,
//                           label: 'Crop Name',
//                           icon: Icons.eco_rounded,
//                           hint: 'e.g., Maize, Rice, Wheat',
//                         ),
//                         const SizedBox(height: 16),
//                         Row(
//                           children: [
//                             Expanded(
//                               child: _buildTextField(
//                                 controller: _landSizeController,
//                                 label: 'Land Size',
//                                 icon: Icons.landscape_rounded,
//                                 hint: 'e.g., 2 acres',
//                               ),
//                             ),
//                             const SizedBox(width: 16),
//                             Expanded(
//                               child: _buildTextField(
//                                 controller: _yieldController,
//                                 label: 'Expected Yield',
//                                 icon: Icons.scale_rounded,
//                                 hint: 'e.g., 1500 kg',
//                               ),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 16),
//                         _buildTextField(
//                           controller: _locationController,
//                           label: 'Location',
//                           icon: Icons.location_on_rounded,
//                           hint: 'e.g., Farm Area A',
//                         ),
//                         const SizedBox(height: 32),

//                         _buildSectionHeader('Important Dates', Icons.event_rounded, Colors.blue),
//                         const SizedBox(height: 20),
//                         _buildDateField(
//                           label: 'Planting Date',
//                           value: _plantingDate,
//                           icon: Icons.spa_rounded,
//                           color: Colors.green,
//                           onTap: () async {
//                             final date = await showDatePicker(
//                               context: context,
//                               initialDate: DateTime.now(),
//                               firstDate: DateTime(2020),
//                               lastDate: DateTime(2030),
//                               builder: (context, child) {
//                                 return Theme(
//                                   data: Theme.of(context).copyWith(
//                                     colorScheme: ColorScheme.light(
//                                       primary: AppColors.primaryGreen,
//                                       onPrimary: Colors.white,
//                                       onSurface: AppColors.darkGreen,
//                                     ),
//                                   ),
//                                   child: child!,
//                                 );
//                               },
//                             );
//                             if (date != null) setState(() => _plantingDate = date);
//                           },
//                         ),
//                         const SizedBox(height: 16),
//                         _buildDateField(
//                           label: 'Harvest Date',
//                           value: _harvestDate,
//                           icon: Icons.agriculture,
//                           color: Colors.orange,
//                           onTap: () async {
//                             final date = await showDatePicker(
//                               context: context,
//                               initialDate: DateTime.now().add(const Duration(days: 90)),
//                               firstDate: DateTime.now(),
//                               lastDate: DateTime(2030),
//                               builder: (context, child) {
//                                 return Theme(
//                                   data: Theme.of(context).copyWith(
//                                     colorScheme: ColorScheme.light(
//                                       primary: AppColors.primaryGreen,
//                                       onPrimary: Colors.white,
//                                       onSurface: AppColors.darkGreen,
//                                     ),
//                                   ),
//                                   child: child!,
//                                 );
//                               },
//                             );
//                             if (date != null) setState(() => _harvestDate = date);
//                           },
//                         ),

//                         if (_plantingDate != null && _harvestDate != null)
//                           Padding(
//                             padding: const EdgeInsets.only(top: 20),
//                             child: Container(
//                               padding: const EdgeInsets.all(20),
//                               decoration: BoxDecoration(
//                                 gradient: LinearGradient(
//                                   colors: [
//                                     AppColors.lightGreen.withOpacity(0.2),
//                                     AppColors.primaryGreen.withOpacity(0.1),
//                                   ],
//                                 ),
//                                 borderRadius: BorderRadius.circular(20),
//                                 border: Border.all(
//                                   color: AppColors.primaryGreen.withOpacity(0.3),
//                                   width: 2,
//                                 ),
//                               ),
//                               child: Row(
//                                 children: [
//                                   Container(
//                                     padding: const EdgeInsets.all(12),
//                                     decoration: BoxDecoration(
//                                       color: AppColors.primaryGreen.withOpacity(0.2),
//                                       shape: BoxShape.circle,
//                                     ),
//                                     child: Icon(
//                                       Icons.schedule_rounded,
//                                       color: AppColors.primaryGreen,
//                                       size: 24,
//                                     ),
//                                   ),
//                                   const SizedBox(width: 16),
//                                   Expanded(
//                                     child: Column(
//                                       crossAxisAlignment: CrossAxisAlignment.start,
//                                       children: [
//                                         Text(
//                                           'Growing Period',
//                                           style: GoogleFonts.poppins(
//                                             fontSize: 13,
//                                             color: Colors.grey.shade600,
//                                             fontWeight: FontWeight.w500,
//                                           ),
//                                         ),
//                                         const SizedBox(height: 4),
//                                         Text(
//                                           '${_harvestDate!.difference(_plantingDate!).inDays} days',
//                                           style: GoogleFonts.poppins(
//                                             fontSize: 22,
//                                             fontWeight: FontWeight.bold,
//                                             color: AppColors.primaryGreen,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),

//                         const SizedBox(height: 40),

//                         // Save Button
//                         Container(
//                           width: double.infinity,
//                           height: 64,
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(20),
//                             gradient: LinearGradient(
//                               colors: [AppColors.primaryGreen, AppColors.secondaryGreen],
//                             ),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: AppColors.primaryGreen.withOpacity(0.4),
//                                 blurRadius: 20,
//                                 offset: const Offset(0, 10),
//                               ),
//                             ],
//                           ),
//                           child: ElevatedButton(
//                             onPressed: _isLoading ? null : _saveCrop,
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.transparent,
//                               shadowColor: Colors.transparent,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(20),
//                               ),
//                             ),
//                             child: _isLoading
//                                 ? const SizedBox(
//                                     height: 28,
//                                     width: 28,
//                                     child: CircularProgressIndicator(
//                                       color: Colors.white,
//                                       strokeWidth: 3,
//                                     ),
//                                   )
//                                 : Row(
//                                     mainAxisAlignment: MainAxisAlignment.center,
//                                     children: [
//                                       const Icon(Icons.add_circle_outline_rounded, size: 28),
//                                       const SizedBox(width: 12),
//                                       Text(
//                                         'Add Crop',
//                                         style: GoogleFonts.poppins(
//                                           fontSize: 18,
//                                           fontWeight: FontWeight.w700,
//                                           color: Colors.white,
//                                           letterSpacing: 0.5,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                           ),
//                         ),
//                         const SizedBox(height: 24),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSectionHeader(String title, IconData icon, Color color) {
//     return Row(
//       children: [
//         Container(
//           padding: const EdgeInsets.all(12),
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: [color.withOpacity(0.2), color.withOpacity(0.1)],
//             ),
//             borderRadius: BorderRadius.circular(14),
//           ),
//           child: Icon(icon, size: 24, color: color),
//         ),
//         const SizedBox(width: 14),
//         Text(
//           title,
//           style: GoogleFonts.poppins(
//             fontSize: 20,
//             fontWeight: FontWeight.bold,
//             color: AppColors.darkGreen,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String label,
//     required IconData icon,
//     required String hint,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(18),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: TextFormField(
//         controller: controller,
//         style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w500),
//         decoration: InputDecoration(
//           labelText: label,
//           hintText: hint,
//           prefixIcon: Container(
//             margin: const EdgeInsets.all(14),
//             padding: const EdgeInsets.all(10),
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [
//                   AppColors.primaryGreen.withOpacity(0.15),
//                   AppColors.primaryGreen.withOpacity(0.08),
//                 ],
//               ),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Icon(icon, color: AppColors.primaryGreen, size: 22),
//           ),
//           filled: true,
//           fillColor: Colors.white,
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(18),
//             borderSide: BorderSide.none,
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(18),
//             borderSide: BorderSide(color: Colors.grey.shade100, width: 2),
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(18),
//             borderSide: BorderSide(color: AppColors.primaryGreen, width: 2.5),
//           ),
//           errorBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(18),
//             borderSide: BorderSide(color: Colors.red.shade300, width: 2),
//           ),
//           focusedErrorBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(18),
//             borderSide: BorderSide(color: Colors.red.shade400, width: 2.5),
//           ),
//           labelStyle: GoogleFonts.poppins(
//             color: Colors.grey.shade700,
//             fontSize: 14,
//             fontWeight: FontWeight.w500,
//           ),
//           hintStyle: GoogleFonts.poppins(
//             color: Colors.grey.shade400,
//             fontSize: 14,
//           ),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
//         ),
//         validator: (value) {
//           if (value == null || value.isEmpty) {
//             return 'Please enter $label';
//           }
//           return null;
//         },
//       ),
//     );
//   }

//   Widget _buildDateField({
//     required String label,
//     required DateTime? value,
//     required IconData icon,
//     required Color color,
//     required VoidCallback onTap,
//   }) {
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(18),
//       child: Container(
//         padding: const EdgeInsets.all(20),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(18),
//           border: Border.all(
//             color: value != null ? color.withOpacity(0.4) : Colors.grey.shade200,
//             width: 2,
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: value != null ? color.withOpacity(0.1) : Colors.black.withOpacity(0.04),
//               blurRadius: 12,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(14),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: value != null
//                       ? [color.withOpacity(0.2), color.withOpacity(0.1)]
//                       : [Colors.grey.shade100, Colors.grey.shade50],
//                 ),
//                 borderRadius: BorderRadius.circular(14),
//               ),
//               child: Icon(
//                 icon,
//                 color: value != null ? color : Colors.grey.shade400,
//                 size: 26,
//               ),
//             ),
//             const SizedBox(width: 18),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     label,
//                     style: GoogleFonts.poppins(
//                       fontSize: 13,
//                       fontWeight: FontWeight.w600,
//                       color: Colors.grey.shade600,
//                     ),
//                   ),
//                   const SizedBox(height: 6),
//                   Text(
//                     value != null
//                         ? '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}'
//                         : 'Select Date',
//                     style: GoogleFonts.poppins(
//                       fontSize: 17,
//                       fontWeight: FontWeight.bold,
//                       color: value != null ? AppColors.darkGreen : Colors.grey.shade400,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Icon(
//               Icons.calendar_today_rounded,
//               size: 20,
//               color: value != null ? color : Colors.grey.shade400,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }