
import 'package:chatApp/market/data/models/markets/market_type.dart';

class MarketCategoryWithTypes {
  final int id;
  final String name;
  final String? slug;
  final String? image;
  final bool status;
  final List<MarketType> types;

  const MarketCategoryWithTypes({
    required this.id,
    required this.name,
    this.slug,
    this.image,
    required this.status,
    required this.types,
  });

  factory MarketCategoryWithTypes.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawTypes = json['types'];

    final List<MarketType> parsedTypes = rawTypes is List
        ? rawTypes
            .whereType<Map>()
            .map(
              (item) => MarketType.fromJson(
                Map<String, dynamic>.from(item),
              ),
            )
            .toList()
        : [];

    return MarketCategoryWithTypes(
      id: _parseInt(json['id']),
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString(),
      image: json['image']?.toString(),
      status: _parseBool(json['status']),
      types: parsedTypes,
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static bool _parseBool(dynamic value) {
    if (value == true || value == 1 || value == '1') {
      return true;
    }

    if (value is String) {
      return value.toLowerCase().trim() == 'true';
    }

    return false;
  }
}