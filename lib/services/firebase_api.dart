// في lib/services/firebase_api.dart

import 'package:chatApp/main.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// هذه الدالة يجب أن تكون خارج أي كلاس (Top-level function)
// لكي تعمل عندما يكون التطبيق في الخلفية أو مغلق
Future<void> handleBackgroundMessage(RemoteMessage message) async {
  print('--- BACKGROUND/TERMINATED MESSAGE ---');
  print('Title: ${message.notification?.title}');
  print('Body: ${message.notification?.body}');
  print('Payload: ${message.data}');
}
class FirebaseApi {
  final _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  // دالة لتهيئة حزمة الإشعارات المحلية
  Future<void> initLocalNotifications() async {
    // إعدادات Android
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher'); // يستخدم أيقونة التطبيق الافتراضية

    // إعدادات iOS
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings();

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _localNotifications.initialize(initializationSettings);
  }

  // الدالة الرئيسية لتهيئة كل شيء يتعلق بالإشعارات
  Future<void> initNotifications() async {
    // طلب الإذن من المستخدم
    await _firebaseMessaging.requestPermission();

    // تهيئة حزمة الإشعارات المحلية
    await initLocalNotifications();

    // إعداد معالج الإشعارات في الخلفية/المغلقة
    FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);

    // إعداد معالج الإشعارات في المقدمة (Foreground)
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      print('--- FOREGROUND MESSAGE RECEIVED ---');

      if (message.notification != null) {
        // إنشاء تفاصيل الإشعار لنظام Android
        const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
          'high_importance_channel', // معرف القناة
          'High Importance Notifications', // اسم القناة
          channelDescription: 'This channel is used for important notifications.',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        );

        const NotificationDetails notificationDetails = NotificationDetails(
          android: androidDetails,
        );

        // عرض الإشعار باستخدام حزمة الإشعارات المحلية
        await _localNotifications.show(
          message.hashCode, // معرف فريد لكل إشعار
          message.notification!.title,
          message.notification!.body,
          notificationDetails,
          payload: message.data.toString(),
        );
      }
    });

    // إعداد معالج الضغط على الإشعار
    await setupInteractedMessage();
  }

  // دالة لإعداد التعامل مع ضغطة الإشعار
  Future<void> setupInteractedMessage() async {
    // الحالة 1: التطبيق مغلق ويتم فتحه من الإشعار
    RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _handleMessageOpenedApp(initialMessage);
    }

    // الحالة 2: التطبيق في الخلفية ويتم فتحه من الإشعار
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);
  }

  // الدالة التي تقوم بالتوجيه الفعلي
  void _handleMessageOpenedApp(RemoteMessage message) {
    print('--- NOTIFICATION PRESSED ---');
    print('Redirecting to notification screen...');

    // استخدم مفتاح الملاحة العام لتوجيه المستخدم
    navigatorKey.currentState?.pushNamed('/notification_screen');
  }
}
