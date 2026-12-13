 
import 'package:chatApp/market/Logic/cubit/Listing_market_categories/market_categories_types_state.dart';
 import 'package:chatApp/market/data/repositories/market_categories_type_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

 
class MarketCategoriesCubit extends Cubit<MarketCategoriesState> {
  final MarketCategoriesRepository repository;

  MarketCategoriesCubit({
    required this.repository,
  }) : super(const MarketCategoriesInitial());

  Future<void> loadCategories({
    bool force = false,
  }) async {
    // منع تكرار الطلب إذا كانت البيانات تُحمّل حاليًا.
    if (!force && state is MarketCategoriesLoading) {
      return;
    }

    emit(const MarketCategoriesLoading());

    try {
      final categories = await repository.getCategoriesWithTypes();

      if (categories.isEmpty) {
        emit(const MarketCategoriesEmpty());
        return;
      }

      emit(
        MarketCategoriesSuccess(categories),
      );
    } catch (e) {
      emit(
        MarketCategoriesError(
          e.toString(),
        ),
      );
    }
  }
}
