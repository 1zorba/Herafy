import 'package:shared_preferences/shared_preferences.dart';

class AdminLocalService {
  Future<Map<String, String?>> getAdminData() async {
    final prefs = await SharedPreferences.getInstance();

    return {
      'name':
          prefs.getString('admin_name') ??
          prefs.getString('name') ??
          'محمد الشرعبي',

      'email':
          prefs.getString('admin_email') ??
          prefs.getString('email') ??
          'admin@hirafi.com',

      'image':
          prefs.getString('admin_image') ??
          prefs.getString('image_url') ??
          prefs.getString('image'),
    };
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString('token') ?? prefs.getString('توكين');
  }

  Future<void> saveAdminData({
    required String name,
    required String email,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('admin_name', name);
    await prefs.setString('admin_email', email);
  }
}
