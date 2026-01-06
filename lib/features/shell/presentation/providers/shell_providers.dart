import 'package:flutter_riverpod/legacy.dart';
import 'package:my_solo_leveling/core/utils/week_date_utils.dart';

enum ShellPage { dailyQuest, profile, admin }

final shellPageProvider = StateProvider<ShellPage>(
  (ref) => ShellPage.dailyQuest,
);

final selectedDayIndexProvider = StateProvider<int>((ref) {
  final now = DateTime.now();
  return WeekDateUtils.weekdayIndexMondayFirst(now.weekday); // 0..6 Mon..Sun
});

final profileStartDateProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  // UI default: show at least 4 weeks. Later: profile creation date.
  return DateTime(
    now.year,
    now.month,
    now.day,
  ).subtract(const Duration(days: 28));
});
