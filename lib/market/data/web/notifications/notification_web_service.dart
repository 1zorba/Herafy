import 'dart:convert';

import 'package:chatApp/services/widgets/ipFun.dart';
import 'package:http/http.dart' as http;

class NotificationWebService {
  final String _ip = ipClass().ip;

  // ============================================================
  // حفظ FCM Token
  // ============================================================

  Future<Map<String, dynamic>> sendTokenToServer(
    String fcmToken,
    String userAuthToken,
  ) async {
    final url = Uri.parse('$_ip/api/fcm-token');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $userAuthToken',
      },
      body: jsonEncode({'fcm_token': fcmToken}),
    );

    print('====================================');
    print('📥 FCM Token Response');
    print('Status: ${response.statusCode}');
    print('Body: ${response.body}');
    print('====================================');

    if (response.statusCode == 200) {
 
      final decoded = json.decode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {'success': true};
    }

    throw Exception(
      'فشل حفظ FCM Token: '
      '${response.statusCode} - ${response.body}',
    );
  }

  // ============================================================
  // جلب الإشعارات
  // ============================================================

  Future<Map<String, dynamic>> getNotifications(String userAuthToken) async {
    final url = Uri.parse('$_ip/api/notifications');

    final response = await http.get(
      url,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $userAuthToken',
      },
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      throw Exception('استجابة الإشعارات غير صحيحة.');
    }

    throw Exception(
      'فشل جلب الإشعارات: '
      '${response.statusCode} - ${response.body}',
    );
  }

  // ============================================================
  // تحديد إشعار كمقروء
  // ============================================================

  Future<Map<String, dynamic>> markAsRead(
    int notificationId,
    String userAuthToken,
  ) async {
    final url = Uri.parse('$_ip/api/notifications/$notificationId/read');

    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $userAuthToken',
      },
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {'success': true};
    }

    throw Exception(
      'فشل تحديد الإشعار كمقروء: '
      '${response.statusCode} - ${response.body}',
    );
  }

  // ============================================================
  // تحديد جميع الإشعارات كمقروءة
  // ============================================================

  Future<Map<String, dynamic>> markAllAsRead(String userAuthToken) async {
    final url = Uri.parse('$_ip/api/notifications/read-all');

    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $userAuthToken',
      },
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {'success': true};
    }

    throw Exception(
      'فشل تحديد جميع الإشعارات كمقروءة: '
      '${response.statusCode} - ${response.body}',
    );
  }

  // ============================================================
  // حذف إشعار
  // ============================================================

  Future<Map<String, dynamic>> deleteNotification(
    int notificationId,
    String userAuthToken,
  ) async {
    final url = Uri.parse('$_ip/api/notifications/$notificationId');

    final response = await http.delete(
      url,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $userAuthToken',
      },
    );

    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {'success': true};
    }

    throw Exception(
      'فشل حذف الإشعار: '
      '${response.statusCode} - ${response.body}',
    );
  }
}
