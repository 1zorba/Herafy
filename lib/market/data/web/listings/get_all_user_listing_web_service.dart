import 'dart:convert';

import 'package:chatApp/market/constance/Api.dart';
import 'package:chatApp/services/widgets/ipFun.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class UserListingWebService {
  // ============================================================
  // Headers
  // ============================================================

  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString('token');

    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // ============================================================
  // GET - جميع إعلانات المستخدم
  // ============================================================

  Future<List<dynamic>> getAllUserListings() async {
    final url = Uri.parse('${ipClass().ip}/api/market/getAllUserListing');

    final headers = await _headers();

    print('========================================');
    print('GET ALL USER LISTINGS');
    print('URL: $url');
    print('========================================');

    final response = await http.get(url, headers: headers);

    print('Status Code: ${response.statusCode}');
    print('Response: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data is List) {
        return data;
      }

      throw Exception('البيانات المستلمة غير صحيحة.');
    }

    throw Exception(_getErrorMessage(response, 'فشل جلب الإعلانات.'));
  }

  // ============================================================
  // PUT - تعديل الإعلان
  // ============================================================

  Future<void> updateListing({
    required int listingId,
    required Map<String, dynamic> data,
  }) async {
    final url = Uri.parse('${ipClass().ip}/api/market/listings/$listingId');

    final headers = await _headers();

    print('========================================');
    print('UPDATE USER LISTING');
    print('URL: $url');
    print('DATA: $data');
    print('========================================');

    final response = await http.put(
      url,
      headers: headers,
      body: jsonEncode(data),
    );

    print('Status Code: ${response.statusCode}');
    print('Response: ${response.body}');

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }

    throw Exception(_getErrorMessage(response, 'فشل تعديل الإعلان.'));
  }

  // ============================================================
  // DELETE - حذف الإعلان
  // ============================================================

  Future<void> deleteListing({required int listingId}) async {
    final url = Uri.parse('${ipClass().ip}/api/market/listings/$listingId');

    final headers = await _headers();

    print('========================================');
    print('DELETE USER LISTING');
    print('URL: $url');
    print('========================================');

    final response = await http.delete(url, headers: headers);

    print('Status Code: ${response.statusCode}');
    print('Response: ${response.body}');

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }

    throw Exception(_getErrorMessage(response, 'فشل حذف الإعلان.'));
  }

  // ============================================================
  // Error Message
  // ============================================================

  String _getErrorMessage(http.Response response, String defaultMessage) {
    try {
      final data = jsonDecode(response.body);

      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
    } catch (_) {}

    if (response.statusCode == 401) {
      return 'انتهت جلسة تسجيل الدخول.';
    }

    if (response.statusCode == 403) {
      return 'ليس لديك صلاحية لتنفيذ هذه العملية.';
    }

    if (response.statusCode == 404) {
      return 'الإعلان غير موجود.';
    }

    return defaultMessage;
  }
}
