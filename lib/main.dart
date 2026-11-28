// import 'package:chatApp/welcome.dart';
// import 'package:chatApp/workers/screen/Home/HomeScreen.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter/material.dart';
// import 'package:chatApp/workers/firebase/services/firebase_api.dart';

// // --- تعريف مفتاح الملاحة العام  ---
// final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp();

//   //  تهيئة الإشعارات باستخدام الكلاس الجديد
//   await FirebaseApi().initNotifications();

//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: MaterialApp(
//         // ---  4. ربط مفتاح الملاحة بالتطبيق
//         navigatorKey: navigatorKey,
//         title: ' Herafy',

//         // البداية أصبحت Splash
//         home: const SingleWelcomeScreen(),

//         debugShowCheckedModeBanner: false,

//         // ---  5. تعريف المسارات التي سيتم استخدامها  ---
//         routes: {
//           // يمكنك هنا إضافة شاشة مخصصة لعرض تفاصيل الإشعار إذا أردت
//           // '/notification_screen': (context) => const NotificationScreen(),
//         },
//       ),
//     );
//   }
// }

import 'package:chatApp/market/presentation/clients/customer_requests/customer_request_details_screen.dart';
import 'package:chatApp/market/presentation/clients/screens/notifications/notification_screen.dart';
import 'package:chatApp/services/screen/Auth/login.dart';
import 'package:chatApp/welcome.dart';
import 'package:chatApp/services/firebase/firebase_options.dart';
import 'package:chatApp/services/screen/Home/HomeScreen.dart';
import 'package:chatApp/services/firebase/services/firebase_api.dart';
import 'package:chatApp/services/screen/Home/NotificationScreen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/main.dart';

// مفتاح الملاحة العام
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await FirebaseApi().initNotifications();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: MaterialApp(
        navigatorKey: navigatorKey,
        title: 'Herafy',
        home: const LoginScreen(),
        debugShowCheckedModeBanner: false,
        routes: {
          '/notification_screen': (context) {
            return const NotificationScreen();
          },

          '/customer_request_details': (context) {
            final requestId = ModalRoute.of(context)!.settings.arguments as int;

            return CustomerRequestDetailsScreen(requestId: requestId);
          },
        },
      ),
    );
  }
}
