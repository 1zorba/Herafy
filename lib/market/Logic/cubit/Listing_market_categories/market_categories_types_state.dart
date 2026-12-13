 
import 'package:chatApp/market/data/models/markets/market_category_with_types.dart';

abstract class MarketCategoriesState {
  const MarketCategoriesState();
}

// ============================================================
// الحالة الابتدائية
// ============================================================

class MarketCategoriesInitial extends MarketCategoriesState {
  const MarketCategoriesInitial();
}

// ============================================================
// جاري تحميل البيانات
// ============================================================

class MarketCategoriesLoading extends MarketCategoriesState {
  const MarketCategoriesLoading();
}

// ============================================================
// تم تحميل البيانات بنجاح
// ============================================================

class MarketCategoriesSuccess extends MarketCategoriesState {
  final List<MarketCategoryWithTypes> categories;

  const MarketCategoriesSuccess(
    this.categories,
  );
}

// ============================================================
// لا توجد بيانات
// ============================================================

class MarketCategoriesEmpty extends MarketCategoriesState {
  const MarketCategoriesEmpty();
}

// ============================================================
// حدث خطأ
// ============================================================

class MarketCategoriesError extends MarketCategoriesState {
  final String message;

  const MarketCategoriesError(
    this.message,
  );
}
 
