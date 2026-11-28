import 'dart:convert';

import 'package:chatApp/market/constance/Api.dart';
import 'package:chatApp/services/widgets/ipFun.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AnalyticsWebService {
  Future<Map<String, dynamic>> getAnalytics(String period) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null || token.isEmpty) {
      throw Exception('لم يتم العثور على رمز تسجيل الدخول');
    }

    final uri = Uri.parse(
      '${ipClass().ip}/api/admin/analytics',
    ).replace(queryParameters: {'period': period});

    final response = await http.get(
      uri,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded['success'] == true) {
        return Map<String, dynamic>.from(decoded['data']);
      }

      throw Exception(decoded['message'] ?? 'تعذر جلب بيانات الإحصائيات');
    }

    if (response.statusCode == 401) {
      throw Exception('انتهت جلسة تسجيل الدخول، يرجى تسجيل الدخول مجدداً');
    }

    if (response.statusCode == 403) {
      throw Exception('ليس لديك صلاحية الوصول إلى الإحصائيات');
    }

    throw Exception('حدث خطأ أثناء الاتصال بالخادم: ${response.statusCode}');
  }
}
