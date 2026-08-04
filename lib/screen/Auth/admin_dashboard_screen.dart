import 'package:chatApp/screen/admin/admin_service.dart';
import 'package:chatApp/screen/admin/admin_stats.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // تأكد من إضافة هذه المكتبة
 

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final AdminService _adminService = AdminService();
  Future<AdminStats>? _statsFuture; // جعلناه nullable بدلاً من late لتجنب الخطأ

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  // دالة لجلب التوكن وتحديث الإحصائيات
  Future<void> _loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token'); // تأكد أنك تحفظ التوكن بهذا الاسم عند تسجيل الدخول
    
    if (token != null) {
      AdminService.token = token; // تعيين التوكن في الخدمة
      setState(() {
        _statsFuture = _adminService.getStats();
      });
    } else {
      // إذا لم يوجد توكن، يمكنك توجيه المستخدم لصفحة تسجيل الدخول
      print("No token found!");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة تحكم المدير'),
        backgroundColor: Colors.red.shade700,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStats, // زر لتحديث البيانات
          ),
        ],
      ),
      body: _statsFuture == null
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder<AdminStats>(
              future: _statsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        'خطأ: ${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                } else if (!snapshot.hasData) {
                  return const Center(child: Text('لا توجد بيانات متاحة'));
                }

                final stats = snapshot.data!;
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      _buildStatCard('المستخدمين', stats.usersCount.toString(), Icons.people, Colors.blue),
                      _buildStatCard('الرسائل', stats.messagesCount.toString(), Icons.message, Colors.green),
                      _buildStatCard('المحادثات', stats.conversationsCount.toString(), Icons.chat, Colors.orange),
                      _buildStatCard('العمال', stats.workersCount.toString(), Icons.work, Colors.purple),
                      _buildStatCard('أصحاب العمل', stats.employersCount.toString(), Icons.business, Colors.teal),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildStatCard(String title, String count, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 40, color: color),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(count, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
