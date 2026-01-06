import 'package:flutter_riverpod/legacy.dart';
import '../../../core/storage/local_storage_provider.dart';
import '../../../core/storage/local_storage_service.dart';
import '../models/task.dart';

final tasksProvider = StateNotifierProvider<TasksController, List<Task>>(
  (ref) => TasksController(ref.read(localStorageProvider)),
);

class TasksController extends StateNotifier<List<Task>> {
  TasksController(this._storage) : super(const []) {
    _load();
  }

  final LocalStorageService _storage;

  Future<void> _load() async {
    final loaded = await _storage.loadTasks();
    state = loaded;
  }

  Future<void> _persist() async {
    await _storage.saveTasks(state);
  }

  void addTask(Task task) {
    state = [...state, task];
    _persist();
  }

  void deleteTask(String id) {
    state = state.where((t) => t.id != id).toList();
    _persist();
  }

  /// ✅ Update an existing task template
  void updateTask(Task updated) {
    state = [
      for (final t in state)
        if (t.id == updated.id) updated else t,
    ];
    _persist();
  }

  /// ✅ Remove task from a specific day only (Mon..Sun = 0..6)
  /// If the task ends up with zero days, it deletes the template.
  void removeDayFromTask(String taskId, int dayIndex) {
    final t = state.firstWhere(
      (e) => e.id == taskId,
      orElse: () => Task(
        id: '__missing__',
        title: '',
        description: '',
        timeMinutes: 0,
        days: const [],
      ),
    );

    if (t.id == '__missing__') return;

    final newDays = [...t.days]..remove(dayIndex);
    if (newDays.isEmpty) {
      deleteTask(taskId);
      return;
    }

    updateTask(t.copyWith(days: newDays..sort()));
  }
}
