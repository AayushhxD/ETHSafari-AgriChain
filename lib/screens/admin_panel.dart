// import 'package:flutter/material.dart';
// import '../theme/colors.dart';

// class AdminPanel extends StatelessWidget {
//   const AdminPanel({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.scaffoldBackground,
//       appBar: AppBar(
//         title: const Text('Admin Panel'),
//         backgroundColor: AppColors.primaryGreen,
//         foregroundColor: Colors.white,
//         elevation: 0,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             Expanded(
//               child: ListView(
//                 children: [
//                   // TODO: List users, crops, transactions
//                   Card(
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     elevation: 2,
//                     child: ListTile(
//                       title: Text('User: John Doe'),
//                       subtitle: Text('Role: Farmer'),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
