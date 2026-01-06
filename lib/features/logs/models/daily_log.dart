import '../../tasks/models/task.dart';

class DailyLogEntry {
  const DailyLogEntry({required this.status, this.snoozedUntilMinutes});

  final TaskStatus status;
  final int? snoozedUntilMinutes;

  DailyLogEntry copyWith({
    TaskStatus? status,
    int? snoozedUntilMinutes,
    bool clearSnooze = false,
  }) {
    return DailyLogEntry(
      status: status ?? this.status,
      snoozedUntilMinutes: clearSnooze
          ? null
          : (snoozedUntilMinutes ?? this.snoozedUntilMinutes),
    );
  }
}
