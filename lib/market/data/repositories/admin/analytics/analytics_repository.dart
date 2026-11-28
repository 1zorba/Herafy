
import 'package:chatApp/market/data/models/analytics/analytics_model.dart';
import 'package:chatApp/market/data/web/admin/analytics/analytics_web_service.dart';

 
class AnalyticsRepository {
  final AnalyticsWebService webService;

  AnalyticsRepository({
    required this.webService,
  });

  Future<AnalyticsModel> getAnalytics(String period) async {
    final response = await webService.getAnalytics(period);

    return AnalyticsModel.fromJson(response);
  }
}
