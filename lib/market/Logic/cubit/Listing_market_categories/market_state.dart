import 'package:chatApp/market/data/models/markets/market_category.dart';


abstract class MarketState {
  const MarketState();
}

class MarketInitial extends MarketState {}

class MarketLoading extends MarketState {}

class CategoriesLoaded extends MarketState {
  final List<MarketCategory> categories;

  const CategoriesLoaded(
    this.categories,
  );
}

class CategoryAdded extends MarketState {
  final MarketCategory category;

  const CategoryAdded(
    this.category,
  );
}

class CategoryUpdated extends MarketState {
  final MarketCategory category;

  const CategoryUpdated(
    this.category,
  );
}

class CategoryDeleted extends MarketState {
  final int categoryId;

  const CategoryDeleted(
    this.categoryId,
  );
}

class MarketError extends MarketState {
  final String message;

  const MarketError(
    this.message,
  );

  
}