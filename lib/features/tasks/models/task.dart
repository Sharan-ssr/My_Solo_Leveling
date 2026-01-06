import 'package:uuid/uuid.dart';

enum TaskStatus { pending, done, missed }

/// Repeating weekly template.
/// Status is NOT stored here. Status lives in DailyLog.
class Task {
  Task({
    String? id,
    required this.title,
    required this.description,
    required this.timeMinutes, // minutes from 00:00
    required this.days, // 0..6 Mon..Sun
  }) : id = id ?? const Uuid().v4();

  final String id;
  final String title;
  final String description;
  final int timeMinutes;
  final List<int> days;

  Task copyWith({
    String? title,
    String? description,
    int? timeMinutes,
    List<int>? days,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      timeMinutes: timeMinutes ?? this.timeMinutes,
      days: days ?? this.days,
    );
  }
}
