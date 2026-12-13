// import 'package:chatApp/workers/screen/Home/constance/colors.dart';
// import 'package:flutter/material.dart';

// Widget error_loading_jobs(){
//     return Center(
//         child: Padding(
//           padding: const EdgeInsets.all(24),

//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,

//             children: [
//               Container(
//                 width: 80,
//                 height: 80,

//                 decoration: BoxDecoration(
//                   color: Colors.red.withOpacity(0.08),
//                   shape: BoxShape.circle,
//                 ),

//                 child: const Icon(
//                   Icons.cloud_off_rounded,
//                   color: Colors.redAccent,
//                   size: 40,
//                 ),
//               ),

//               const SizedBox(height: 18),

//               const Text(
//                 'تعذر تحميل المهن',
//                 style: TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                   color: Color(0xFF1E293B),
//                 ),
//               ),

//               const SizedBox(height: 8),

//               Text(
//                 'حدث خطأ أثناء الاتصال بالخادم.\n'
//                 'تأكد من الإنترنت وحاول مرة أخرى.',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(color: Colors.grey.shade600, height: 1.5),
//               ),

//               const SizedBox(height: 20),

//               ElevatedButton.icon(
//                 onPressed: _loadJobCategories;
//                 icon: const Icon(Icons.refresh_rounded),

//                 label: const Text('إعادة المحاولة'),

//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: primaryColor,
//                   foregroundColor: Colors.white,

//                   elevation: 0,

//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 24,
//                     vertical: 13,
//                   ),

//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(14),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
// }