import 'package:chatApp/market/Logic/cubit/Listing_market_categories/mark_type_cubit.dart';
import 'package:chatApp/market/Logic/cubit/Listing_market_categories/mark_type_state.dart';
import 'package:chatApp/market/data/repositories/market_category_repository.dart';
import 'package:chatApp/market/data/repositories/market_repository_type.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:chatApp/market/data/models/markets/market_type.dart';

class MarketTypeCubit extends Cubit<MarketTypeState> {
  final MarketTypeRepository repository;

  MarketTypeCubit({required this.repository}) : super(MarketTypetInitial());

  List<MarketType> types = [];

  /// ==============================
  /// جلب الأنواع
  /// ==============================

  Future<void> getTypes() async {
    emit(MarketTypeLoading());

    try {
      final result = await repository.getTypes();

      types = result;

      emit(TypesLoaded(types));
    } catch (e) {
      emit(MarketTypeError(e.toString().replaceFirst('Exception: ', '')));
    }
  }

  /// ==============================
  /// إضافة نوع
  /// ==============================

  Future<void> addType({
    required int categoryId,
    required String name,
    String? slug,
    String? description,
    String? image,
    String? icon,
    int? sortOrder,
    bool? isActive,
  }) async {
    emit(MarketTypeLoading());

    try {
      final type = await repository.addType(
        categoryId: categoryId,
        name: name,
        slug: slug,
        description: description,
        imagePath: image,
        icon: icon,
        sortOrder: sortOrder,
        isActive: isActive,
      );

      types = [...types, type];

      emit(TypeAdded(type));

      emit(TypesLoaded(types));
    } catch (e) {
      emit(MarketTypeError(e.toString().replaceFirst('Exception: ', '')));
    }
  }

  /// ==============================
  /// تعديل نوع
  /// ==============================

  Future<void> updateType({
    required int id,
    required int categoryId,
    required String name,
    String? slug,
    String? description,
    String? image,
    String? icon,
    int? sortOrder,
    bool? isActive,
  }) async {
    emit(MarketTypeLoading());

    try {
      final updatedType = await repository.updateType(
        id: id,
        categoryId: categoryId,
        name: name,
        slug: slug,
        description: description,
        imagePath: image,
        icon: icon,
        sortOrder: sortOrder,
        isActive: isActive,
      );

      types = types.map((type) {
        if (type.id == id) {
          return updatedType;
        }

        return type;
      }).toList();

      emit(TypeUpdated(updatedType));

      emit(TypesLoaded(types));
    } catch (e) {
      emit(MarketTypeError(e.toString().replaceFirst('Exception: ', '')));
    }
  }

  /// ==============================
  /// حذف نوع
  /// ==============================

  Future<void> deleteType(int id) async {
    emit(MarketTypeLoading());

    try {
      final message = await repository.deleteType(id);

      types = types.where((type) => type.id != id).toList();

      emit(TypeDeleted(typeId: id, message: message));

      emit(TypesLoaded(types));
    } catch (e) {
      emit(MarketTypeError(e.toString().replaceFirst('Exception: ', '')));
    }
  }
}
