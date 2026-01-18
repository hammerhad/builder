import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'user_model.dart';

part 'task_model.freezed.dart';
part 'task_model.g.dart';

enum TaskLane {
  now,
  next,
  later,
  done,
}

enum TaskPriority {
  low,
  medium,
  high,
  urgent,
}

enum TaskEffort {
  small,  // S - ~15 min
  medium, // M - ~30-60 min
  large,  // L - ~2+ hours
}

enum RecurrenceType {
  none,
  daily,
  weekly,
  monthly,
  custom,
}

@freezed
class TaskModel with _$TaskModel {
  const TaskModel._();

  const factory TaskModel({
    required String id,
    required String userId,
    required String title,
    String? description,
    @Default(TaskLane.now) TaskLane lane,
    @Default(TaskPriority.medium) TaskPriority priority,
    @Default(TaskEffort.medium) TaskEffort effort,
    @Default([]) List<String> tags,
    String? category, // gym, business, mind, social, discipline
    @TimestampConverter() DateTime? dueDate,
    @TimestampConverter() DateTime? scheduledDate,
    @Default(RecurrenceType.none) RecurrenceType recurrence,
    @Default([]) List<int> recurrenceDays, // For custom recurrence
    @Default(false) bool isCompleted,
    @TimestampConverter() DateTime? completedAt,
    @Default(0) int sortOrder,
    String? parentTaskId, // For subtasks
    @Default([]) List<String> subtaskIds,
    @TimestampConverter() DateTime? createdAt,
    @TimestampConverter() DateTime? updatedAt,
  }) = _TaskModel;

  factory TaskModel.fromJson(Map<String, dynamic> json) =>
      _$TaskModelFromJson(json);

  factory TaskModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TaskModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }

  bool get isOverdue {
    if (dueDate == null || isCompleted) return false;
    return DateTime.now().isAfter(dueDate!);
  }

  int get priorityValue {
    switch (priority) {
      case TaskPriority.low:
        return 1;
      case TaskPriority.medium:
        return 2;
      case TaskPriority.high:
        return 3;
      case TaskPriority.urgent:
        return 4;
    }
  }

  int get effortMinutes {
    switch (effort) {
      case TaskEffort.small:
        return 15;
      case TaskEffort.medium:
        return 45;
      case TaskEffort.large:
        return 120;
    }
  }
}

@freezed
class TaskStats with _$TaskStats {
  const factory TaskStats({
    @Default(0) int totalTasks,
    @Default(0) int completedToday,
    @Default(0) int completedThisWeek,
    @Default(0) int completedThisMonth,
    @Default(0) int overdue,
    @Default({}) Map<String, int> byCategory,
    @Default({}) Map<String, int> byPriority,
  }) = _TaskStats;

  factory TaskStats.fromJson(Map<String, dynamic> json) =>
      _$TaskStatsFromJson(json);
}
