
class JobCategory {
  final int id;
  final String name;
  final String imageUrl;
  final String query;
  final String role;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  JobCategory({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.query,
    required this.role,
    this.createdAt,
    this.updatedAt,
  });

  factory JobCategory.fromJson(Map<String, dynamic> json) {
    return JobCategory(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      imageUrl: json['image_url']?.toString() ?? '',
      query: json['query']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }
}