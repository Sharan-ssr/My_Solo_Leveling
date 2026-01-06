class WeekDateUtils {
  /// Monday-first index: Mon=0..Sun=6
  static int weekdayIndexMondayFirst(int weekday) => (weekday + 6) % 7;

  /// Monday of the week containing [date]
  static DateTime startOfWeekMonday(DateTime date) {
    final idx = weekdayIndexMondayFirst(date.weekday);
    final d = DateTime(date.year, date.month, date.day);
    return d.subtract(Duration(days: idx));
  }

  /// Selected date from current week + tab index
  static DateTime dateForSelectedTab(DateTime now, int selectedDayIndex) {
    final start = startOfWeekMonday(now);
    return start.add(Duration(days: selectedDayIndex));
  }

  /// YYYY-MM-DD
  static String dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
