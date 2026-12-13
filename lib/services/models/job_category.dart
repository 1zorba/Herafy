class JobCategory {
  final int id;
  final String name;
  final String imageUrl;

  JobCategory({
    required this.id,
    required this.name,
    required this.imageUrl,
  });

  factory JobCategory.fromJson(Map<String, dynamic> json) {
    return JobCategory(
      id: json['id'],
      name: json['name'] ?? '',
      imageUrl: json['image_url'] ?? '',
    );
  }
}