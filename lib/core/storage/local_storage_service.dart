import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/logs/models/daily_log.dart';
import '../../features/tasks/models/task.dart';

class LocalStorageService {
  static const _kTasks = 'tasks_v1';
  static const _kDailyLogs = 'daily_logs_v1';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _p() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  // -------- Tasks (templates) --------

  Future<List<Task>> loadTasks() async {
    final prefs = await _p();
    final raw = prefs.getString(_kTasks);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => _taskFromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveTasks(List<Task> tasks) async {
    final prefs = await _p();
    final encoded = jsonEncode(tasks.map(_taskToJson).toList());
    await prefs.setString(_kTasks, encoded);
  }

  // -------- Daily logs --------
  /// Map<dateKey, Map<taskId, DailyLogEntry>>
  Future<Map<String, Map<String, DailyLogEntry>>> loadDailyLogs() async {
    final prefs = await _p();
    final raw = prefs.getString(_kDailyLogs);
    if (raw == null || raw.isEmpty) return const {};

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final out = <String, Map<String, DailyLogEntry>>{};

      for (final dateEntry in decoded.entries) {
        final dateKey = dateEntry.key;
        final inner = (dateEntry.value as Map<String, dynamic>);
        final innerOut = <String, DailyLogEntry>{};

        for (final taskEntry in inner.entries) {
          innerOut[taskEntry.key] = _logEntryFromJson(
            taskEntry.value as Map<String, dynamic>,
          );
        }

        out[dateKey] = innerOut;
      }

      return out;
    } catch (_) {
      return const {};
    }
  }

  Future<void> saveDailyLogs(
    Map<String, Map<String, DailyLogEntry>> logs,
  ) async {
    final prefs = await _p();

    final toSave = <String, dynamic>{};
    for (final dateEntry in logs.entries) {
      toSave[dateEntry.key] = dateEntry.value.map(
        (taskId, entry) => MapEntry(taskId, _logEntryToJson(entry)),
      );
    }

    await prefs.setString(_kDailyLogs, jsonEncode(toSave));
  }

  // -------- JSON helpers --------

  Map<String, dynamic> _taskToJson(Task t) => {
    'id': t.id,
    'title': t.title,
    'description': t.description,
    'timeMinutes': t.timeMinutes,
    'days': t.days,
  };

  Task _taskFromJson(Map<String, dynamic> m) => Task(
    id: m['id'] as String?,
    title: (m['title'] as String?) ?? '',
    description: (m['description'] as String?) ?? '',
    timeMinutes: (m['timeMinutes'] as num?)?.toInt() ?? 0,
    days: ((m['days'] as List<dynamic>?) ?? const [])
        .map((e) => (e as num).toInt())
        .toList(),
  );

  Map<String, dynamic> _logEntryToJson(DailyLogEntry e) => {
    'status': e.status.name, // "pending/done/missed"
    'snoozedUntilMinutes': e.snoozedUntilMinutes,
  };

  DailyLogEntry _logEntryFromJson(Map<String, dynamic> m) {
    final statusStr = (m['status'] as String?) ?? 'pending';
    final status = TaskStatus.values.firstWhere(
      (s) => s.name == statusStr,
      orElse: () => TaskStatus.pending,
    );

    return DailyLogEntry(
      status: status,
      snoozedUntilMinutes: (m['snoozedUntilMinutes'] as num?)?.toInt(),
    );
  }
}
