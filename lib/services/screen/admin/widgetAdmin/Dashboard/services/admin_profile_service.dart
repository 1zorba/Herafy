import 'dart:convert';
import 'dart:io';

 
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AdminProfileService {
  // ضع هنا نفس Base URL الموجود في AdminService

  static const String baseUrl = 'http://192.168.50.72:8000/api';

  Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String email,
    required String token,
    File? image,
  }) async {
    final uri = Uri.parse('$baseUrl/admin/profile/update');

    final request = http.MultipartRequest('POST', uri);

    request.headers.addAll({
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    });

    request.fields['name'] = name.trim();
    request.fields['email'] = email.trim();

    if (image != null) {
      request.files.add(await http.MultipartFile.fromPath('image', image.path));
    }

    final streamedResponse = await request.send();

    final response = await http.Response.fromStream(streamedResponse);

    final Map<String, dynamic> data =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final prefs = await SharedPreferences.getInstance();

      final user = data['user'] as Map<String, dynamic>;

      await prefs.setString('admin_name', user['name']?.toString() ?? name);

      await prefs.setString('admin_email', user['email']?.toString() ?? email);

      final imageUrl = user['image_url']?.toString();

      if (imageUrl != null && imageUrl.isNotEmpty) {
        await prefs.setString('admin_image', imageUrl);
      }

      return data;
    }

    throw Exception(data['message']?.toString() ?? 'فشل تحديث الملف الشخصي');
  }
}
