import 'dart:io';

import 'package:chatApp/market/data/models/markets/market_category.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

 import '../../../data/repositories/market_category_repository.dart';
import 'market_state.dart';

class MarketCubit extends Cubit<MarketState> {
  final MarketRepository repository;

  MarketCubit({
    required this.repository,
  }) : super(MarketInitial());

  List<MarketCategory> categories = [];

  Future<void> getCategories() async {
    emit(MarketLoading());

    try {
      categories = await repository.getCategories();

      emit(
        CategoriesLoaded(categories),
      );
    } catch (e) {
      emit(
        MarketError(
          e.toString().replaceFirst(
            'Exception: ',
            '',
          ),
        ),
      );
    }
  }

  Future<void> addCategory({
    required String name,
    String? slug,
    String? description,
    String? icon,
    File? image,
    bool isActive = true,
  }) async {
    emit(MarketLoading());

    try {
      final category =
          await repository.addCategory(
        name: name,
        slug: slug,
        description: description,
        icon: icon,
        image: image,
        isActive: isActive,
      );

      categories.add(category);

      emit(
        CategoryAdded(category),
      );
    } catch (e) {
      emit(
        MarketError(
          e.toString().replaceFirst(
            'Exception: ',
            '',
          ),
        ),
      );
    }
  }

  Future<void> updateCategory({
    required int id,
    required String name,
    String? slug,
    String? description,
    String? icon,
    File? image,
    bool isActive = true,
  }) async {
    emit(MarketLoading());

    try {
      final category =
          await repository.updateCategory(
        id: id,
        name: name,
        slug: slug,
        description: description,
        icon: icon,
        image: image,
        isActive: isActive,
      );

      final index = categories.indexWhere(
        (item) => item.id == id,
      );

      if (index != -1) {
        categories[index] = category;
      }

      emit(
        CategoryUpdated(category),
      );
    } catch (e) {
      emit(
        MarketError(
          e.toString().replaceFirst(
            'Exception: ',
            '',
          ),
        ),
      );
    }
  }

  Future<void> deleteCategory(int id) async {
    emit(MarketLoading());

    try {
      await repository.deleteCategory(id);

      categories.removeWhere(
        (item) => item.id == id,
      );

      emit(
        CategoryDeleted(id),
      );
    } catch (e) {
      emit(
        MarketError(
          e.toString().replaceFirst(
            'Exception: ',
            '',
          ),
        ),
      );
    }
  }
}