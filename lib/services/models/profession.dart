class Profession {
  final int id;
  final int jobCategoryId;
  final String name;
  final String query;

  Profession({
    required this.id,
    required this.jobCategoryId,
    required this.name,
    required this.query,
  });

  factory Profession.fromJson(Map<String, dynamic> json) {
    return Profession(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,

      jobCategoryId:
          int.tryParse(json['job_category_id']?.toString() ?? '') ?? 0,

      name: json['name']?.toString() ?? '',

      query: json['query']?.toString() ?? '',
    );
  }
}
