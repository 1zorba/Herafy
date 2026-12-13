class AdminStats {
  final int usersCount;
  final int messagesCount;
  final int conversationsCount;
  final int workersCount;
  final int CategoriesCount;
  final int TeachersCount;
  final int employersCount;

  AdminStats({
    required this.usersCount,
    required this.messagesCount,
    required this.conversationsCount,
    required this.workersCount,
    required this.CategoriesCount,
    required this.TeachersCount,
    required this.employersCount,
  });

  factory AdminStats.fromJson(Map<String, dynamic> json) {
    return AdminStats(
      usersCount: json['users_count'] ?? 0,
      messagesCount: json['messages_count'] ?? 0,
      conversationsCount: json['conversations_count'] ?? 0,
      workersCount: json['workers_count'] ?? 0,
      CategoriesCount: json['CategoriesCount'] ?? 0,
      TeachersCount: json['Teachers_count'] ?? 0,
      employersCount: json['employers_count'] ?? 0,
    );
  }
}
