import 'package:chatApp/market/data/models/markets/market_type.dart';
import 'package:chatApp/market/data/web/admin/listing/Listing_CURD.dart';

class MarketTypeRepository {
  final ListingTypeWebService typeWebService;

  MarketTypeRepository({required this.typeWebService});

  /// جلب جميع الأنواع
  Future<List<MarketType>> getTypes() async {
    final response = await typeWebService.getTypes();

    final List data = response['data'] ?? [];

    return data
        .map((item) => MarketType.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  /// جلب نوع واحد
  Future<MarketType> getType(int id) async {
    final response = await typeWebService.getType(id);

    return MarketType.fromJson(Map<String, dynamic>.from(response['data']));
  }

  /// إضافة نوع
  Future<MarketType> addType({
    required int categoryId,
    required String name,
    String? slug,
    String? description,
    String? imagePath,
    String? icon,
    int? sortOrder,
    bool? isActive,
  }) async {
    final response = await typeWebService.addType(
      categoryId: categoryId,
      name: name,
      slug: slug,
      description: description,
      imagePath: imagePath,
      icon: icon,
      sortOrder: sortOrder,
      isActive: isActive,
    );

    return MarketType.fromJson(Map<String, dynamic>.from(response['data']));
  }

  /// تعديل نوع
  Future<MarketType> updateType({
    required int id,
    required int categoryId,
    required String name,
    String? slug,
    String? description,
    String? imagePath,
    String? icon,
    int? sortOrder,
    bool? isActive,
  }) async {
    final response = await typeWebService.updateType(
      id: id,
      categoryId: categoryId,
      name: name,
      slug: slug,
      description: description,
      imagePath: imagePath,
      icon: icon,
      sortOrder: sortOrder,
      isActive: isActive,
    );

    return MarketType.fromJson(Map<String, dynamic>.from(response['data']));
  }

  /// حذف نوع
  Future<String> deleteType(int id) async {
    final response = await typeWebService.deleteType(id);

    return response['message']?.toString() ?? 'تم حذف النوع بنجاح.';
  }
}
