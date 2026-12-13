class MarketCategory {
  final int id;
  final String name;
  final String? slug;
  final String? image;
  final bool? status;

  const MarketCategory({
    required this.id,
    required this.name,
    this.slug,
    this.image,
    required this.status,
  });

  factory MarketCategory.fromJson(Map<String, dynamic> json) {
    return MarketCategory(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      slug: json['slug'],
      image: json['image'],
      status: _parseStatus(json['status']),
    );
  }

  static bool _parseStatus(dynamic value) {
    if (value == true) return true;
    if (value == 1) return true;
    if (value == '1') return true;
    if (value == 'true') return true;

    return false;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'image': image,
      'status': status,
    };
  }
}
