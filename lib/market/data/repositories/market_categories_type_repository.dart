
import 'package:chatApp/market/data/models/markets/market_category_with_types.dart';
import 'package:chatApp/market/data/web/admin/market/market_categories_web_type_service.dart';
 
class MarketCategoriesRepository {
  final MarketCategoriesWebService webService;

  MarketCategoriesRepository({
    required this.webService,
  });

  Future<List<MarketCategoryWithTypes>>
      getCategoriesWithTypes() async {
    final response =
        await webService.getCategoriesWithTypes();

    dynamic rawData = response;

    // إذا كانت الاستجابة داخل data
    if (response is Map &&
        response['data'] is List) {
      rawData = response['data'];
    }

    // إذا كانت الاستجابة تحتوي على عنصر واحد
    if (rawData is Map &&
        rawData['types'] is List) {
      rawData = [rawData];
    }

    if (rawData is! List) {
      throw Exception(
        'تنسيق بيانات الفئات غير صحيح.',
      );
    }

    return rawData
        .whereType<Map>()
        .map(
          (item) => MarketCategoryWithTypes.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }
}