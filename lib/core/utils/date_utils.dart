class AppDateUtils {
  AppDateUtils._();

  static String timeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  static bool isExpired(DateTime dateTime, Duration ttl) {
    return DateTime.now().difference(dateTime) > ttl;
  }
}
