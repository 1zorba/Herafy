import 'package:chatApp/pages/aboutUs.dart';
import 'package:chatApp/screen/admin/admin_dashboard_screen.dart';
import 'package:chatApp/screen/Home/job_listings_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:chatApp/services/firebase_api.dart';

import 'screen/Auth/login.dart';
import 'screen/splash_screen.dart';

// --- ▼▼▼ 2. تعريف مفتاح الملاحة العام ▼▼▼ ---
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  //  تهيئة الإشعارات باستخدام الكلاس الجديد
  await FirebaseApi().initNotifications();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return 
    
    MaterialApp(
      // --- ▼▼▼ 4. ربط مفتاح الملاحة بالتطبيق
      navigatorKey: navigatorKey,
      title: ' Herafy',
 
      // البداية أصبحت Splash
      home: const SplashScreen(),

      debugShowCheckedModeBanner: false,

      // --- ▼▼▼ 5. تعريف المسارات التي سيتم استخدامها ▼▼▼ ---
      routes: {
        // يمكنك هنا إضافة شاشة مخصصة لعرض تفاصيل الإشعار إذا أردت
        // '/notification_screen': (context) => const NotificationScreen(),
      },
    );
  }
}
