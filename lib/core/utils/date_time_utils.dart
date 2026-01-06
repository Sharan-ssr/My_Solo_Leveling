import 'package:intl/intl.dart';

class DateTimeUtils {
  static String hourLabel(int hour24) {
    // 0 -> 12 AM, 13 -> 1 PM
    final dt = DateTime(2020, 1, 1, hour24);
    return DateFormat('h a').format(dt);
  }

  static int weekdayIndexMondayFirst(int dartWeekday) {
    // Dart: Mon=1..Sun=7, we want Mon=0..Sun=6
    return dartWeekday - 1;
  }
}
