import 'dart:convert';
import 'dart:io';
import 'package:chatApp/widgets/ipFun.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

final String ip = ipClass().ip;

class apiUser {
   String _baseUrl = ip;

  Future<bool> regeisterApi(
    String name,
    String email,
    String password,
    String phone,
    File? imageFile,
    String role,
    String? profession,
     double latitude, 
    double longitude, 
    String address,
    // ------------------------------------------
  ) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse("$_baseUrl/api/register"),
    );
    try {
    
      request.fields['name'] = name;
      request.fields['email'] = email;
      request.fields['password'] = password;
      request.fields['phone'] = phone;
      request.fields['role'] = role;
      if (profession != null && profession.isNotEmpty) {
        request.fields['profession'] = profession;
      }

       request.fields['latitude'] = latitude
          .toString(); 
      request.fields['longitude'] = longitude
          .toString(); 
      request.fields['address'] = address;
      // ---------------------------------------------

      if (imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath('image', imageFile.path),
        );
      }

      // إرسال الطلب
      var response = await request.send();

      // التحقق مما إذا كانت الاستجابة ناجحة أم لا
      if (response.statusCode == 201) {
        print("التسجيل ناجح (استجابة 201 من الخادم).");
        return true;
      } else {
        // إذا فشلت العملية، اطبع رمز الحالة وجسم الاستجابة
        final responseBody = await response.stream.bytesToString();
        print("--- فشل التسجيل ---");
        print("رمز الحالة: ${response.statusCode}");
        print("رسالة الخطأ من الخادم: $responseBody");
        print("--------------------");
        return false;
      }
    } catch (e) {
      print("خطأ استثنائي في regeisterApi: $e");
      return false;
    }
  }

  // --- دالة تسجيل الدخول ---
  String resultMessage = '';
  Future<Map<String, dynamic>?> loginApi(String email, String password) async {
    try {
      Map<String, String> requestBody = {'email': email, 'password': password};

       var response = await http.post(
        Uri.parse("$_baseUrl/api/login"),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        print("تسجيل الدخول ناجح!");

         final Map<String, dynamic> responseData = jsonDecode(response.body);

        // طباعة للتحقق 
        print('Login data received from server: $responseData');

        // إرجاع الخريطة الكاملة التي تحتوي على 'token' و 'user'
        return responseData;  
      } else {
        // تحسين معالجة الأخطاء
        final errorData = jsonDecode(response.body);
        resultMessage =
            errorData['message'] ?? 'فشل تسجيل الدخول. يرجى التحقق من بياناتك.';
        print("فشل تسجيل الدخول (كود: ${response.statusCode}): $resultMessage");
        return null;
      }
    } catch (e) {
      resultMessage = 'حدث خطأ أثناء الاتصال بالخادم: $e';
      print("خطأ استثنائي في loginApi: $e");
      return null;
    }
  }

  // --- دالة جلب الملف الشخصي ---
  Future<Map<String, dynamic>> getUserProfile(String token) async {
    final response = await http.get(
      Uri.parse("$_baseUrl/api/user"),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
        'Failed to load user profile. Status code: ${response.statusCode}',
      );
    }
  }

  /// دالة لإرسال بيانات الملف الشخصي (إنشاء أو تحديث)
  Future<bool> createOrUpdateProfile({
    required String token,
    required String skills,
    required String experience,
    required double rating,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$_baseUrl/api/profile"),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token', // <-- المصادقة ضرورية
        },
        body: jsonEncode({
          'Skills': skills,
          'Experience': experience,
          'Rating': rating,
        }),
      );

      if (response.statusCode == 200) {
        print(" تم تحديث/إنشاء الملف الشخصي بنجاح!");
        return true;
      } else {
        print("  فشل تحديث الملف الشخصي. رمز الحالة: ${response.statusCode}");
        print("رسالة الخطأ من الخادم: ${response.body}");
        return false;
      }
    } catch (e) {
      print("  حدث خطأ استثنائي في createOrUpdateProfile: $e");
      return false;
    }
  }

  // ---  دالة جديدة لجلب المستخدمين حسب المهنة   ---
  Future<List<dynamic>> getUsersByProfession(String profession) async {
     final Uri url = Uri.parse('$_baseUrl/api/users/profession/$profession');

    print("--- API CALL ---");
    print("Requesting URL: $url");
    print("----------------");

    final response = await http.get(
      url,
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode == 200) {
      print("Users fetched successfully for profession: $profession");
      return jsonDecode(response.body);
    } else {
      print("Failed to fetch users. Status code: ${response.statusCode}");
      print("Response body: ${response.body}");
      throw Exception('Failed to load users for profession: $profession');
    }
  }

  Future<List<dynamic>> getMyJobRequests() async {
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
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load job requests: ${response.statusCode}');
    }
  }
}
