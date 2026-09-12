// import 'package:chatApp/pages/contact.dart';
// import 'package:chatApp/pages/help.dart';
// import 'package:chatApp/screen/Auth/clients/profile.dart';
// import 'package:chatApp/screen/Auth/login.dart';
// import 'package:chatApp/screen/Home/constance/colors.dart';
// import 'package:chatApp/screen/Home/conversations_screen.dart';
// import 'package:chatApp/screen/Home/my_job_requests_screen.dart..dart';
// import 'package:chatApp/screen/Home/sent_requests_screen.dart';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// Widget drawer(BuildContext context) {
//   return Drawer(
//     backgroundColor: Colors.white,
//     child: FutureBuilder<String?>(
//       future: SharedPreferences.getInstance().then(
//         (prefs) => prefs.getString('user_role'),
//       ),
//       builder: (context, snapshot) {
//         final userRole = snapshot.data;

//         return ListView(
//           padding: EdgeInsets.zero,
//           children: [
//             // ------------------------------------------------
//             // Header
//             // ------------------------------------------------
//             Container(
//               padding: const EdgeInsets.only(
//                 top: 50,
//                 bottom: 24,
//                 left: 20,
//                 right: 20,
//               ),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [primaryColor, secondaryColor],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//                 borderRadius: const BorderRadius.only(
//                   bottomLeft: Radius.circular(24),
//                   bottomRight: Radius.circular(24),
//                 ),
//               ),
//               child: Column(
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.all(4),
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       border: Border.all(color: accentCyan, width: 2),
//                     ),
//                     child: const CircleAvatar(
//                       radius: 38,
//                       backgroundImage: AssetImage('images/logo/logo3.jpg'),
//                     ),
//                   ),

//                   const SizedBox(height: 12),

//                   const Text(
//                     "تطبيق حرفي",
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),

//                   const SizedBox(height: 4),

//                   Text(
//                     "أهلاً بك في منصتك الخدمية",
//                     style: TextStyle(
//                       color: Colors.white.withOpacity(0.8),
//                       fontSize: 13,
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             const SizedBox(height: 12),

//             // ------------------------------------------------
//             // الملف الشخصي
//             // ------------------------------------------------
//             _buildDrawerItem(
//               icon: Icons.person_outline_rounded,
//               title: 'الملف الشخصي',
//               iconColor: primaryColor,
//               onTap: () {
//                 Navigator.pop(context);

//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => ProfileScreen()),
//                 );
//               },
//             ),

//             const Padding(
//               padding: EdgeInsets.symmetric(horizontal: 16),
//               child: Divider(height: 16),
//             ),

//             // ------------------------------------------------
//             // حسب نوع المستخدم
//             // ------------------------------------------------
//             if (snapshot.connectionState == ConnectionState.waiting)
//               const ListTile(
//                 leading: SizedBox(
//                   width: 20,
//                   height: 20,
//                   child: CircularProgressIndicator(strokeWidth: 2),
//                 ),
//                 title: Text('جاري تحميل القائمة...'),
//               )
//             else if (userRole == 'worker' || userRole == 'teacher')
//               _buildDrawerItem(
//                 icon: Icons.move_to_inbox_rounded,
//                 title: 'طلبات العمل الواردة',
//                 iconColor: Colors.green,
//                 onTap: () {
//                   Navigator.pop(context);

//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => const MyJobRequestsScreen(),
//                     ),
//                   );
//                 },
//               )
//             else if (userRole == 'employee')
//               _buildDrawerItem(
//                 icon: Icons.outbox_rounded,
//                 title: 'طلباتي المرسلة',
//                 iconColor: Colors.amber.shade700,
//                 onTap: () {
//                   Navigator.pop(context);

//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => const SentRequestsScreen(),
//                     ),
//                   );
//                 },
//               ),

//             // ------------------------------------------------
//             // المحادثات
//             // ------------------------------------------------
//             _buildDrawerItem(
//               icon: Icons.chat_bubble_outline_rounded,
//               title: 'محادثاتي',
//               iconColor: Colors.blue,
//               onTap: () {
//                 Navigator.pop(context);

//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) => ConversationsScreen(),
//                   ),
//                 );
//               },
//             ),

//             const Padding(
//               padding: EdgeInsets.symmetric(horizontal: 16),
//               child: Divider(height: 16),
//             ),

//             // ------------------------------------------------
//             // تواصل معنا
//             // ------------------------------------------------
//             _buildDrawerItem(
//               icon: Icons.contact_mail_outlined,
//               title: 'تواصل معنا',
//               iconColor: Colors.teal,
//               onTap: () {
//                 Navigator.pop(context);

//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => ContactUsScreen()),
//                 );
//               },
//             ),

//             // ------------------------------------------------
//             // عن التطبيق
//             // ------------------------------------------------
//             _buildDrawerItem(
//               icon: Icons.info_outline_rounded,
//               title: 'عن التطبيق',
//               iconColor: Colors.indigo,
//               onTap: () {
//                 Navigator.pop(context);

//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => AboutDialog()),
//                 );
//               },
//             ),

//             // ------------------------------------------------
//             // مساعدة
//             // ------------------------------------------------
//             _buildDrawerItem(
//               icon: Icons.help_outline_rounded,
//               title: 'مساعدة',
//               iconColor: Colors.purple,
//               onTap: () {
//                 Navigator.pop(context);

//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => HelpScreen()),
//                 );
//               },
//             ),

//             const Padding(
//               padding: EdgeInsets.symmetric(horizontal: 16),
//               child: Divider(height: 16),
//             ),

//             // ------------------------------------------------
//             // تسجيل الخروج
//             // ------------------------------------------------
//             _buildDrawerItem(
//               icon: Icons.logout_rounded,
//               title: 'تسجيل الخروج',
//               iconColor: Colors.redAccent,
//               textColor: const Color.fromRGBO(255, 82, 82, 1),
//               onTap: handleLogout(context).toString,
//             ),

//             const SizedBox(height: 20),
//           ],
//         );
//       },
//     ),
//   );
// }

 


// // Widget _buildDrawerItem({
// //   required IconData icon,
// //   required String title,
// //   required Color iconColor,
// //   required VoidCallback onTap,
// //   Color textColor = const Color(0xFF334155),
// // }) {
// //   return Padding(
// //     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),

// //     child: ListTile(
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),

// //       leading: Container(
// //         padding: const EdgeInsets.all(8),

// //         decoration: BoxDecoration(
// //           color: iconColor.withOpacity(0.12),
// //           borderRadius: BorderRadius.circular(10),
// //         ),

// //         child: Icon(icon, color: iconColor, size: 22),
// //       ),

// //       title: Text(
// //         title,
// //         style: TextStyle(
// //           color: textColor,
// //           fontWeight: FontWeight.w600,
// //           fontSize: 14,
// //         ),
// //       ),

// //       trailing: const Icon(
// //         Icons.arrow_forward_ios_rounded,
// //         size: 14,
// //         color: Colors.grey,
// //       ),

// //       onTap: onTap,
// //     ),
// //   );
// // }
