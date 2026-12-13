import 'dart:io';

import 'package:chatApp/market/data/models/markets/market_category.dart';
import 'package:chatApp/market/data/web/admin/market/categories_CURD.dart';
import 'package:chatApp/market/data/web/admin/market/showListCategoreis.dart';

class MarketRepository {
  final AddCategoryWebService addCategoryWebService;
  final ShowListCategoriesWebService showListCategoriesWebService;

  MarketRepository({
    required this.addCategoryWebService,
    required this.showListCategoriesWebService,
  });

  Future<List<MarketCategory>> getCategories() async {
    final response = await showListCategoriesWebService.getCategories();

    List data;

    if (response is List) {
      data = response;
    } else if (response is Map && response['data'] is List) {
      data = response['data'];
    } else {
      throw Exception('صيغة بيانات الفئات غير صحيحة');
    }

    return data
        .map((item) => MarketCategory.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<MarketCategory> addCategory({
    required String name,
    String? slug,
    String? description,
    String? icon,
    File? image,
    bool isActive = true,
  }) async {
    final response = await addCategoryWebService.addCategory(
      name: name,
      slug: slug,
      description: description,
      icon: icon,
      isActive: isActive,
      image: image,
    );

    final data = response['data'] != null
        ? response['data']
        : response;

    return MarketCategory.fromJson(Map<String, dynamic>.from(data));
  }

  Future<MarketCategory> updateCategory({
    required int id,
    required String name,
    String? slug,
    String? description,
    String? icon,
    File? image,
    bool isActive = true,
  }) async {
    final response = await addCategoryWebService.updateCategory(
      id: id,
      name: name,
      slug: slug,
      description: description,
      icon: icon,
      isActive: isActive,
      image: image,
    );

    final data = response['data'] != null
        ? response['data']
        : response;

    return MarketCategory.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> deleteCategory(int id) async {
    await addCategoryWebService.deleteCategory(id);
  }
}
