import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'user_model.dart';

part 'habit_model.freezed.dart';
part 'habit_model.g.dart';

enum HabitGoalType {
  check,    // Simple yes/no
  count,    // Number of times
  minutes,  // Duration
}

enum HabitScheduleType {
  daily,
  weekdays,
  weekends,
  custom,
}

@freezed
class HabitModel with _$HabitModel {
  const HabitModel._();

  const factory HabitModel({
    required String id,
    required String userId,
    required String name,
    String? description,
    required String color,
    required String icon,
    @Default(HabitGoalType.check) HabitGoalType goalType,
    @Default(1) int goalValue, // For count: target count, for minutes: target minutes
    @Default(HabitScheduleType.daily) HabitScheduleType scheduleType,
    @Default([1, 2, 3, 4, 5, 6, 7]) List<int> scheduleDays, // 1=Mon, 7=Sun
    String? reminderTime,
    @Default(true) bool reminderEnabled,
    @Default(0) int currentStreak,
    @Default(0) int bestStreak,
    @Default(0) int streakFreezes,
    @Default(true) bool isActive,
    @Default(0) int sortOrder,
    String? category, // gym, business, mind, social, discipline
    @TimestampConverter() DateTime? createdAt,
    @TimestampConverter() DateTime? updatedAt,
  }) = _HabitModel;

  factory HabitModel.fromJson(Map<String, dynamic> json) =>
      _$HabitModelFromJson(json);

  factory HabitModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return HabitModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }

  bool isScheduledForDay(int weekday) {
    switch (scheduleType) {
      case HabitScheduleType.daily:
        return true;
      case HabitScheduleType.weekdays:
        return weekday >= 1 && weekday <= 5;
      case HabitScheduleType.weekends:
        return weekday == 6 || weekday == 7;
      case HabitScheduleType.custom:
        return scheduleDays.contains(weekday);
    }
  }
}

@freezed
class HabitLog with _$HabitLog {
  const HabitLog._();

  const factory HabitLog({
    required String id, // format: yyyy-MM-dd_habitId
    required String habitId,
    required String userId,
    required String date, // yyyy-MM-dd
    @Default(false) bool completed,
    @Default(0) int value, // For count/minutes type
    String? note,
    @Default(false) bool usedStreakFreeze,
    @TimestampConverter() DateTime? completedAt,
    @TimestampConverter() DateTime? createdAt,
  }) = _HabitLog;

  factory HabitLog.fromJson(Map<String, dynamic> json) =>
      _$HabitLogFromJson(json);

  factory HabitLog.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return HabitLog.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }

  double get intensity {
    if (!completed) return 0.0;
    return value > 0 ? (value / 100).clamp(0.2, 1.0) : 1.0;
  }
}

@freezed
class HabitStats with _$HabitStats {
  const factory HabitStats({
    required String habitId,
    @Default(0) int totalCompletions,
    @Default(0) int totalDaysTracked,
    @Default(0.0) double completionRate,
    @Default(0) int currentStreak,
    @Default(0) int bestStreak,
    @Default(0) int totalValue, // Sum of values for count/minutes
    @Default({}) Map<String, int> weekdayCompletions, // "1": 10, "2": 8, etc.
    @Default([]) List<MonthlyStats> monthlyStats,
  }) = _HabitStats;

  factory HabitStats.fromJson(Map<String, dynamic> json) =>
      _$HabitStatsFromJson(json);
}

@freezed
class MonthlyStats with _$MonthlyStats {
  const factory MonthlyStats({
    required String month, // yyyy-MM
    @Default(0) int completions,
    @Default(0) int scheduled,
    @Default(0.0) double rate,
  }) = _MonthlyStats;

  factory MonthlyStats.fromJson(Map<String, dynamic> json) =>
      _$MonthlyStatsFromJson(json);
}
