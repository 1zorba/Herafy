import 'dart:convert';
import 'package:chatApp/services/models/admin/admin_stats.dart';
import 'package:chatApp/services/widgets/ipFun.dart';
import 'package:http/http.dart' as http;

class AdminService {
  static String? token;
  final String ip = ipClass().ip;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<AdminStats> getStats() async {
    try {
      final response = await http.get(
        Uri.parse('$ip/api/admin/stats'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return AdminStats.fromJson(data);
      } else {
        throw Exception('فشل في جلب البيانات: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('حدث خطأ أثناء الاتصال بالخادم: $e');
    }
  }

  Future<List<dynamic>> getUsers({String? role}) async {
    try {
      String url = '$ip/api/admin/users';
      if (role != null) {
        url += '?role=$role';
      }

      final response = await http.get(Uri.parse(url), headers: _headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['users'];
      } else {
        throw Exception('فشل في جلب قائمة المستخدمين');
      }
    } catch (e) {
      throw Exception('خطأ في الاتصال: $e');
    }
  }

  Future<bool> deleteUser(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$ip/api/admin/users/$id'),
        headers: _headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
