import 'package:flutter/material.dart' show TimeOfDay;
import 'package:intl/intl.dart';

/// Start times shows like "10:00 AM".
class TimeUtils {
  TimeUtils._();
  static final _fmt = DateFormat('h:mm a', 'en_US');

  static String format(TimeOfDay t) =>
      _fmt.format(DateTime(2000, 1, 1, t.hour, t.minute));

  static TimeOfDay parse(String s) {
    try {
      final d = _fmt.parse(s);
      return TimeOfDay(hour: d.hour, minute: d.minute);
    } catch (_) {
      return const TimeOfDay(hour: 10, minute: 0);
    }
  }

  static int toMinutes(String s) {
    final t = parse(s);
    return t.hour * 60 + t.minute;
  }

  static TimeOfDay fromMinutes(int m) {
    final x = m % (24 * 60);
    return TimeOfDay(hour: x ~/ 60, minute: x % 60);
  }
}
