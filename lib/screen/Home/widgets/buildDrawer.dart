
//   import 'package:chatApp/models/job_category.dart';
// import 'package:chatApp/screen/Home/widgets/wedgetsAuth.dart';
// import 'package:flutter/material.dart';

// Widget buildDrawerItem({
//     required IconData icon,
//     required String title,
//     required Color iconColor,
//     required VoidCallback onTap,
//     Color textColor = const Color(0xFF334155),
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),

//       child: ListTile(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),

//         leading: Container(
//           padding: const EdgeInsets.all(8),

//           decoration: BoxDecoration(
//             color: iconColor.withOpacity(0.12),
//             borderRadius: BorderRadius.circular(10),
//           ),

//           child: Icon(icon, color: iconColor, size: 22),
//         ),

//         title: Text(
//           title,
//           style: TextStyle(
//             color: textColor,
//             fontWeight: FontWeight.w600,
//             fontSize: 14,
//           ),
//         ),

//         trailing: const Icon(
//           Icons.arrow_forward_ios_rounded,
//           size: 14,
//           color: Colors.grey,
//         ),

//         onTap: onTap,
//       ),
//     );
//   }


//   List<JobCategory> _jobCategories = [];

//   bool _isLoading = true;
//   String? _errorMessage;
//   Widget _buildJobsSection() {
//     // ----------------------------------------------------------
//     // Loading
//     // ----------------------------------------------------------

//     if (_isLoading) {
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             SizedBox(
//               width: 42,
//               height: 42,
//               child: CircularProgressIndicator(
//                 strokeWidth: 3,
//                 color: primaryColor,
//               ),
//             ),

//             const SizedBox(height: 14),

//             Text(
//               'جاري تحميل المهن...',
//               style: TextStyle(
//                 color: Colors.grey.shade600,
//                 fontSize: 14,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ],
//         ),
//       );
//     }

//     // ----------------------------------------------------------
//     // Error
//     // ----------------------------------------------------------

//     if (_errorMessage != null) {
//       return Center(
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
//                 onPressed: _loadJobCategories,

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
//     }

//     // ----------------------------------------------------------
//     // لا توجد بيانات
//     // ----------------------------------------------------------

//     if (_jobCategories.isEmpty) {
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,

//           children: [
//             Icon(
//               Icons.work_off_outlined,
//               size: 60,
//               color: Colors.grey.shade400,
//             ),

//             const SizedBox(height: 14),

//             const Text(
//               'لا توجد مهن حالياً',
//               style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
//             ),

//             const SizedBox(height: 16),

//             OutlinedButton.icon(
//               onPressed: _loadJobCategories,

//               icon: const Icon(Icons.refresh_rounded),

//               label: const Text('تحديث'),

//               style: OutlinedButton.styleFrom(
//                 foregroundColor: primaryColor,
//                 side: BorderSide(color: primaryColor),
//               ),
//             ),
//           ],
//         ),
//       );
//     }

//     // ----------------------------------------------------------
//     // لا توجد نتائج بحث
//     // ----------------------------------------------------------

//     if (_filteredJobs.isEmpty) {
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,

//           children: [
//             Icon(
//               Icons.search_off_rounded,
//               size: 60,
//               color: Colors.grey.shade400,
//             ),

//             const SizedBox(height: 14),

//             const Text(
//               'لا توجد نتائج',
//               style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
//             ),

//             const SizedBox(height: 6),

//             Text(
//               'لم نجد مهنة تطابق "$_searchQuery"',
//               textAlign: TextAlign.center,
//               style: TextStyle(color: Colors.grey.shade600),
//             ),
//           ],
//         ),
//       );
//     }

//     // ----------------------------------------------------------
//     // عرض المهن
//     // ----------------------------------------------------------

//     return RefreshIndicator(
//       color: primaryColor,

//       onRefresh: _loadJobCategories,

//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 12.0),

//         child: JobGrid(jobCategories: _filteredJobs),
//       ),
//     );
//   }
