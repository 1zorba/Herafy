import 'dart:convert';
import 'dart:io';

import 'package:chatApp/services/widgets/ipFun.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

final String ip = ipClass().ip;

class apiUser {
  String _baseUrl = ip;

  // ============================================================
  // تسجيل المستخدم
  // ============================================================

Future<bool> regeisterApi(
  String name,
  String email,
  String password,
  String phone,
  File? imageFile,
  String role,
  int? jobId,
  double latitude,
  double longitude,
  String address,
) async {
  final request = http.MultipartRequest(
    'POST',
    Uri.parse('$_baseUrl/api/register'),
  );

  try {
    request.headers['Accept'] = 'application/json';

    request.fields['name'] = name;
    request.fields['email'] = email;
    request.fields['password'] = password;
    request.fields['phone'] = phone;
    request.fields['role'] = role;
    request.fields['latitude'] = latitude.toString();
    request.fields['longitude'] = longitude.toString();
    request.fields['address'] = address;

    if (jobId != null) {
      request.fields['job_id'] = jobId.toString();
    }

    if (imageFile != null && await imageFile.exists()) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          imageFile.path,
          filename: imageFile.path.split('/').last,
        ),
      );
      print('IMAGE ATTACHED: ${imageFile.path}');
    } else {
      print('IMAGE MISSING OR FILE NOT FOUND: ${imageFile?.path}');
    }

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    print('REGISTER STATUS: ${response.statusCode}');
    // print('REGISTER BODY: $responseBody');

    return response.statusCode == 201 || response.statusCode == 200;
  } catch (e) {
    print('خطأ استثنائي في regeisterApi: $e');
    return false;
  }
}
  // ============================================================
  // تسجيل الدخول
  // ============================================================

  String resultMessage = '';

  Future<Map<String, dynamic>?> loginApi(String email, String password) async {
    try {
      final Map<String, String> requestBody = {
        'email': email,
        'password': password,
      };

      final response = await http.post(
        Uri.parse('$_baseUrl/api/login'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        print('تسجيل الدخول ناجح!');

        final Map<String, dynamic> responseData = jsonDecode(response.body);

        // print('Login data received from server: $responseData');

        return responseData;
      }

      try {
        final errorData = jsonDecode(response.body);

        resultMessage =
            errorData['message'] ?? 'فشل تسجيل الدخول. يرجى التحقق من بياناتك.';
      } catch (_) {
        resultMessage = 'فشل تسجيل الدخول. رمز الحالة: ${response.statusCode}';
      }

      print(
        'فشل تسجيل الدخول '
        '(كود: ${response.statusCode}): $resultMessage',
      );

      return null;
    } catch (e) {
      resultMessage = 'حدث خطأ أثناء الاتصال بالخادم: $e';

      print('خطأ استثنائي في loginApi: $e');

      return null;
    }
  }

  // ============================================================
  // جلب الملف الشخصي
  // ============================================================

  Future<Map<String, dynamic>> getUserProfile(String token) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/api/user'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception(
      'Failed to load user profile. '
      'Status code: ${response.statusCode}',
    );
  }

  // ============================================================
  // إنشاء أو تحديث الملف الشخصي
  // ============================================================

  Future<bool> createOrUpdateProfile({
    required String token,
    required String skills,
    required String experience,
    required double rating,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'Skills': skills,
          'Experience': experience,
          'Rating': rating,
        }),
      );

      if (response.statusCode == 200) {
        print('تم تحديث/إنشاء الملف الشخصي بنجاح!');
        return true;
      }

      print(
        'فشل تحديث الملف الشخصي. '
        'رمز الحالة: ${response.statusCode}',
      );

      print('رسالة الخطأ: ${response.body}');

      return false;
    } catch (e) {
      print('حدث خطأ استثنائي في createOrUpdateProfile: $e');

      return false;
    }
  }

  // ============================================================
  // جلب المستخدمين حسب المهنة
  // ============================================================

  Future<List> getUsersByProfession(String profession) async {
    final Uri url = Uri.parse('$_baseUrl/api/users/profession/$profession');

    print('--- API CALL ---');
    print('Requesting URL: $url');
    print('----------------');

    final response = await http.get(
      url,
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      print(
        'Users fetched successfully '
        'for profession: $profession',
      );

      return jsonDecode(response.body);
    }

    print(
      'Failed to fetch users. '
      'Status code: ${response.statusCode}',
    );

    print('Response body: ${response.body}');

    throw Exception('Failed to load users for profession: $profession');
  }

  // ============================================================
  // طلبات الوظائف الخاصة بي
  // ============================================================

  Future<List> getMyJobRequests() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString('token');

    if (token == null) {
      throw Exception('User not authenticated');
    }

    final url = Uri.parse('$_baseUrl/api/my-job-requests');

    final response = await http.get(
      url,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception(
      'Failed to load job requests: '
      '${response.statusCode}',
    );
  }

  // ============================================================
  // جلب العاملين / المعلمين حسب الفئة
  // ============================================================
  Future<List<dynamic>> getUsersByCategory(int categoryId) async {
    final url = Uri.parse('$_baseUrl/api/getUsersByCategory/$categoryId');

    final response = await http.get(
      url,
      headers: {'Accept': 'application/json'},
    );

    print('STATUS: ${response.statusCode}');
    print('BODY: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception(
        'فشل تحميل المستخدمين: ${response.statusCode}\n${response.body}',
      );
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! List) {
      throw Exception('استجابة المستخدمين ليست List');
    }

    return decoded;
  }
}
