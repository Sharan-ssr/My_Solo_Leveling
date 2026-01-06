import 'package:flutter_riverpod/legacy.dart';

import '../../../core/storage/local_storage_provider.dart';
import '../../../core/storage/local_storage_service.dart';
import '../../tasks/models/task.dart';
import '../models/daily_log.dart';

/// Map<dateKey, Map<taskId, DailyLogEntry>>
final dailyLogProvider =
    StateNotifierProvider<
      DailyLogController,
      Map<String, Map<String, DailyLogEntry>>
    >((ref) => DailyLogController(ref.read(localStorageProvider)));

class DailyLogController
    extends StateNotifier<Map<String, Map<String, DailyLogEntry>>> {
  DailyLogController(this._storage) : super(const {}) {
    _load();
  }

  final LocalStorageService _storage;

  Future<void> _load() async {
    final loaded = await _storage.loadDailyLogs();
    state = loaded;
  }

  Future<void> _persist() async {
    await _storage.saveDailyLogs(state);
  }

  TaskStatus statusFor(String dateKey, String taskId) {
    return state[dateKey]?[taskId]?.status ?? TaskStatus.pending;
  }

  int? snoozeFor(String dateKey, String taskId) {
    return state[dateKey]?[taskId]?.snoozedUntilMinutes;
  }

  void setStatus(String dateKey, String taskId, TaskStatus status) {
    final dateMap = Map<String, DailyLogEntry>.from(state[dateKey] ?? const {});
    dateMap[taskId] = DailyLogEntry(status: status);
    state = {...state, dateKey: dateMap};
    _persist();
  }

  void snooze(String dateKey, String taskId, int snoozeMinutesFromNow) {
    final now = DateTime.now();
    final nowMinutes = now.hour * 60 + now.minute;
    final until = (nowMinutes + snoozeMinutesFromNow).clamp(0, 24 * 60 - 1);

    final dateMap = Map<String, DailyLogEntry>.from(state[dateKey] ?? const {});
    final existing = dateMap[taskId];

    final existingStatus = existing?.status ?? TaskStatus.pending;
    if (existingStatus == TaskStatus.done ||
        existingStatus == TaskStatus.missed) {
      return;
    }

    dateMap[taskId] =
        (existing ?? const DailyLogEntry(status: TaskStatus.pending)).copyWith(
          snoozedUntilMinutes: until,
        );

    state = {...state, dateKey: dateMap};
    _persist();
  }

  void removeTaskEverywhere(String taskId) {
    final newState = <String, Map<String, DailyLogEntry>>{};
    for (final entry in state.entries) {
      final m = Map<String, DailyLogEntry>.from(entry.value);
      m.remove(taskId);
      newState[entry.key] = m;
    }
    state = newState;
    _persist();
  }
}
