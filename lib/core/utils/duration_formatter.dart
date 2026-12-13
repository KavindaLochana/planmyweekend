class DurationFormatter {
  DurationFormatter._();

  /// 45 -> "45 min", 120 -> "2 h", 90 -> "1 h 30 min"
  static String format(int minutes) {
    if (minutes < 60) return '$minutes min';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '$h h' : '$h h $m min';
  }
}
