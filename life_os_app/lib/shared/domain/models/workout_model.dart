import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'user_model.dart';

part 'workout_model.freezed.dart';
part 'workout_model.g.dart';

@freezed
class Exercise with _$Exercise {
  const factory Exercise({
    required String id,
    required String name,
    String? muscleGroup,
    String? equipment,
    @Default(false) bool isCustom,
  }) = _Exercise;

  factory Exercise.fromJson(Map<String, dynamic> json) =>
      _$ExerciseFromJson(json);
}

@freezed
class ExerciseSet with _$ExerciseSet {
  const factory ExerciseSet({
    required int setNumber,
    @Default(0) int reps,
    @Default(0.0) double weight,
    int? rpe, // Rate of Perceived Exertion 1-10
    @Default(false) bool isWarmup,
    @Default(false) bool isDropSet,
    @Default(false) bool isCompleted,
    String? notes,
  }) = _ExerciseSet;

  factory ExerciseSet.fromJson(Map<String, dynamic> json) =>
      _$ExerciseSetFromJson(json);
}

@freezed
class WorkoutExercise with _$WorkoutExercise {
  const factory WorkoutExercise({
    required String exerciseId,
    required String exerciseName,
    @Default([]) List<ExerciseSet> sets,
    String? notes,
    int? restSeconds,
    @Default(0) int sortOrder,
  }) = _WorkoutExercise;

  factory WorkoutExercise.fromJson(Map<String, dynamic> json) =>
      _$WorkoutExerciseFromJson(json);

  double get totalVolume {
    return sets
        .where((s) => s.isCompleted && !s.isWarmup)
        .fold(0.0, (sum, set) => sum + (set.reps * set.weight));
  }

  int get completedSets {
    return sets.where((s) => s.isCompleted && !s.isWarmup).length;
  }
}

@freezed
class WorkoutTemplate with _$WorkoutTemplate {
  const WorkoutTemplate._();

  const factory WorkoutTemplate({
    required String id,
    required String userId,
    required String name,
    String? description,
    @Default([]) List<WorkoutExercise> exercises,
    @Default([]) List<String> tags,
    String? muscleGroups, // "Push", "Pull", "Legs", "Full Body", etc.
    @Default(0) int estimatedMinutes,
    @Default(false) bool isDefault, // System template
    @Default(0) int timesUsed,
    @TimestampConverter() DateTime? lastUsed,
    @TimestampConverter() DateTime? createdAt,
  }) = _WorkoutTemplate;

  factory WorkoutTemplate.fromJson(Map<String, dynamic> json) =>
      _$WorkoutTemplateFromJson(json);

  factory WorkoutTemplate.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return WorkoutTemplate.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }
}

@freezed
class WorkoutSession with _$WorkoutSession {
  const WorkoutSession._();

  const factory WorkoutSession({
    required String id,
    required String userId,
    String? templateId,
    required String name,
    @Default([]) List<WorkoutExercise> exercises,
    @TimestampConverter() DateTime? startedAt,
    @TimestampConverter() DateTime? completedAt,
    @Default(0) int durationMinutes,
    @Default(0.0) double totalVolume,
    int? overallRpe,
    String? notes,
    @Default(false) bool isCompleted,
    @TimestampConverter() DateTime? createdAt,
  }) = _WorkoutSession;

  factory WorkoutSession.fromJson(Map<String, dynamic> json) =>
      _$WorkoutSessionFromJson(json);

  factory WorkoutSession.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return WorkoutSession.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }

  double get calculatedVolume {
    return exercises.fold(0.0, (sum, ex) => sum + ex.totalVolume);
  }

  int get totalSets {
    return exercises.fold(0, (sum, ex) => sum + ex.completedSets);
  }
}

@freezed
class ExerciseProgress with _$ExerciseProgress {
  const factory ExerciseProgress({
    required String exerciseId,
    required String exerciseName,
    @Default([]) List<ProgressEntry> entries,
  }) = _ExerciseProgress;

  factory ExerciseProgress.fromJson(Map<String, dynamic> json) =>
      _$ExerciseProgressFromJson(json);
}

@freezed
class ProgressEntry with _$ProgressEntry {
  const factory ProgressEntry({
    @TimestampConverter() required DateTime? date,
    required double maxWeight,
    required int maxReps,
    required double volume,
  }) = _ProgressEntry;

  factory ProgressEntry.fromJson(Map<String, dynamic> json) =>
      _$ProgressEntryFromJson(json);
}

@freezed
class GymStats with _$GymStats {
  const factory GymStats({
    @Default(0) int totalSessions,
    @Default(0) int sessionsThisWeek,
    @Default(0) int sessionsThisMonth,
    @Default(0) int currentStreak,
    @Default(0) int bestStreak,
    @Default(0.0) double totalVolume,
    @Default(0.0) double weeklyVolume,
    @Default({}) Map<String, double> personalBests, // exerciseId: maxWeight
    @Default([]) List<double> weeklyVolumeHistory, // Last 12 weeks
  }) = _GymStats;

  factory GymStats.fromJson(Map<String, dynamic> json) =>
      _$GymStatsFromJson(json);
}
