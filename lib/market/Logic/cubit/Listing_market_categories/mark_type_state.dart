import 'package:chatApp/market/data/models/markets/market_type.dart';

abstract class MarketTypeState {
  const MarketTypeState();
}

/// الحالة الابتدائية
class MarketTypetInitial extends MarketTypeState {}

/// تحميل
class MarketTypeLoading extends MarketTypeState {}

/// الأنواع تم تحميلها
class TypesLoaded extends MarketTypeState {
  final List<MarketType> types;

  const TypesLoaded(this.types);
}

/// نوع تمت إضافته
class TypeAdded extends MarketTypeState {
  final MarketType type;

  const TypeAdded(this.type);
}

/// نوع تم تعديله
class TypeUpdated extends MarketTypeState {
  final MarketType type;

  const TypeUpdated(this.type);
}

/// نوع تم حذفه
class TypeDeleted extends MarketTypeState {
  final int typeId;
  final String message;

  const TypeDeleted({
    required this.typeId,
    required this.message,
  });
}

/// خطأ
class MarketTypeError extends MarketTypeState {
  final String message;

  const MarketTypeError(this.message);
}