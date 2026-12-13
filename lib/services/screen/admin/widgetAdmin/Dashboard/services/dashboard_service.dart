
import 'package:chatApp/services/data/services/admin_service.dart';
import 'package:chatApp/services/models/admin/admin_stats.dart';

class DashboardService {
  final AdminService _adminService = AdminService();

  Future<AdminStats> getDashboardStats(String token) async {
    AdminService.token = token;

    return await _adminService.getStats();
  }
}
