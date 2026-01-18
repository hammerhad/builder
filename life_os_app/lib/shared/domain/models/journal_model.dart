import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'user_model.dart';

part 'journal_model.freezed.dart';
part 'journal_model.g.dart';

@freezed
class MoodEntry with _$MoodEntry {
  const MoodEntry._();

  const factory MoodEntry({
    required String id, // format: yyyy-MM-dd
    required String userId,
    required String date, // yyyy-MM-dd
    required int mood,     // 1-10
    required int energy,   // 1-10
    required int stress,   // 1-10
    String? highlight,     // "What mattered today?"
    @Default([]) List<String> factors, // sleep, exercise, social, work, etc.
    @TimestampConverter() DateTime? createdAt,
    @TimestampConverter() DateTime? updatedAt,
  }) = _MoodEntry;

  factory MoodEntry.fromJson(Map<String, dynamic> json) =>
      _$MoodEntryFromJson(json);

  factory MoodEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MoodEntry.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }

  double get overallScore => (mood + energy + (10 - stress)) / 3;
}

@freezed
class JournalEntry with _$JournalEntry {
  const JournalEntry._();

  const factory JournalEntry({
    required String id,
    required String userId,
    required String date, // yyyy-MM-dd
    required String content,
    String? title,
    @Default([]) List<String> tags,
    @Default([]) List<String> imageUrls,
    int? mood, // Optional mood attached to entry
    @Default(false) bool isPrivate,
    @Default(false) bool isFavorite,
    @TimestampConverter() DateTime? createdAt,
    @TimestampConverter() DateTime? updatedAt,
  }) = _JournalEntry;

  factory JournalEntry.fromJson(Map<String, dynamic> json) =>
      _$JournalEntryFromJson(json);

  factory JournalEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return JournalEntry.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }
}

@freezed
class MoodStats with _$MoodStats {
  const factory MoodStats({
    @Default(0.0) double avgMood,
    @Default(0.0) double avgEnergy,
    @Default(0.0) double avgStress,
    @Default('') String bestDay,      // Day of week with highest avg mood
    @Default('') String worstDay,     // Day of week with lowest avg mood
    @Default([]) List<MoodCorrelation> correlations,
    @Default([]) List<DailyMoodData> dailyHistory, // Last 30 days
    @Default([]) List<WeeklyMoodData> weeklyHistory, // Last 12 weeks
  }) = _MoodStats;

  factory MoodStats.fromJson(Map<String, dynamic> json) =>
      _$MoodStatsFromJson(json);
}

@freezed
class MoodCorrelation with _$MoodCorrelation {
  const factory MoodCorrelation({
    required String factor,      // e.g., "habits_completed", "gym_session", "sleep"
    required String description, // e.g., "Your mood is 20% higher on days you complete all habits"
    required double correlation, // -1.0 to 1.0
    required bool isPositive,
  }) = _MoodCorrelation;

  factory MoodCorrelation.fromJson(Map<String, dynamic> json) =>
      _$MoodCorrelationFromJson(json);
}

@freezed
class DailyMoodData with _$DailyMoodData {
  const factory DailyMoodData({
    required String date,
    required int mood,
    required int energy,
    required int stress,
  }) = _DailyMoodData;

  factory DailyMoodData.fromJson(Map<String, dynamic> json) =>
      _$DailyMoodDataFromJson(json);
}

@freezed
class WeeklyMoodData with _$WeeklyMoodData {
  const factory WeeklyMoodData({
    required String week, // yyyy-Wxx
    required double avgMood,
    required double avgEnergy,
    required double avgStress,
  }) = _WeeklyMoodData;

  factory WeeklyMoodData.fromJson(Map<String, dynamic> json) =>
      _$WeeklyMoodDataFromJson(json);
}

@freezed
class Insight with _$Insight {
  const factory Insight({
    required String id,
    required String type,    // streak, pattern, correlation, achievement
    required String title,
    required String message,
    String? actionLabel,
    String? actionRoute,
    @Default(false) bool isDismissed,
    @TimestampConverter() DateTime? createdAt,
    @TimestampConverter() DateTime? expiresAt,
  }) = _Insight;

  factory Insight.fromJson(Map<String, dynamic> json) =>
      _$InsightFromJson(json);
}
