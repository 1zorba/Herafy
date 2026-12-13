class ListingTimeAgo {
  ListingTimeAgo._();

  static String format(DateTime? createdAt) {
    if (createdAt == null) {
      return '';
    }

    final now = DateTime.now();
    final publishedAt = createdAt.toLocal();

    if (publishedAt.isAfter(now)) {
      return 'الآن';
    }

    final difference = now.difference(publishedAt);

    if (difference.inSeconds < 60) {
      return 'الآن';
    }

    if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;

      if (minutes == 1) return 'منذ دقيقة';
      if (minutes == 2) return 'منذ دقيقتين';
      if (minutes < 11) return 'منذ $minutes دقائق';

      return 'منذ $minutes دقيقة';
    }

    if (difference.inHours < 24) {
      final hours = difference.inHours;

      if (hours == 1) return 'منذ ساعة';
      if (hours == 2) return 'منذ ساعتين';
      if (hours < 11) return 'منذ $hours ساعات';

      return 'منذ $hours ساعة';
    }

    if (difference.inDays == 1) {
      return 'منذ يوم';
    }

    if (difference.inDays == 2) {
      return 'منذ يومين';
    }

    if (difference.inDays < 7) {
      return 'منذ ${difference.inDays} أيام';
    }

    if (difference.inDays < 30) {
      final weeks = difference.inDays ~/ 7;

      return weeks == 1 ? 'منذ أسبوع' : 'منذ $weeks أسابيع';
    }

    if (difference.inDays < 365) {
      final months = difference.inDays ~/ 30;

      return months == 1 ? 'منذ شهر' : 'منذ $months أشهر';
    }

    final years = difference.inDays ~/ 365;

    return years == 1 ? 'منذ سنة' : 'منذ $years سنوات';
  }
}
