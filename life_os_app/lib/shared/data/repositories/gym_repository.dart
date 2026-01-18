import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/models/models.dart';
import 'auth_repository.dart';

final gymRepositoryProvider = Provider<GymRepository>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  return GymRepository(FirebaseFirestore.instance, authRepo);
});

final workoutTemplatesProvider = StreamProvider<List<WorkoutTemplate>>((ref) {
  return ref.watch(gymRepositoryProvider).watchTemplates();
});

final workoutSessionsProvider = StreamProvider<List<WorkoutSession>>((ref) {
  return ref.watch(gymRepositoryProvider).watchRecentSessions();
});

class GymRepository {
  final FirebaseFirestore _firestore;
  final AuthRepository _authRepo;

  GymRepository(this._firestore, this._authRepo);

  String? get _userId => _authRepo.currentUserId;

  CollectionReference<Map<String, dynamic>> get _templatesCollection {
    if (_userId == null) throw Exception('User not authenticated');
    return _firestore.collection('users').doc(_userId).collection('workouts');
  }

  CollectionReference<Map<String, dynamic>> get _sessionsCollection {
    if (_userId == null) throw Exception('User not authenticated');
    return _firestore.collection('users').doc(_userId).collection('workoutSessions');
  }

  // ============ TEMPLATES ============

  Stream<List<WorkoutTemplate>> watchTemplates() {
    if (_userId == null) return Stream.value([]);

    return _templatesCollection
        .orderBy('lastUsed', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => WorkoutTemplate.fromFirestore(doc))
            .toList());
  }

  Future<List<WorkoutTemplate>> getTemplates() async {
    if (_userId == null) return [];

    final snapshot = await _templatesCollection
        .orderBy('lastUsed', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => WorkoutTemplate.fromFirestore(doc))
        .toList();
  }

  Future<WorkoutTemplate?> getTemplate(String templateId) async {
    final doc = await _templatesCollection.doc(templateId).get();
    if (!doc.exists) return null;
    return WorkoutTemplate.fromFirestore(doc);
  }

  Future<String> createTemplate(WorkoutTemplate template) async {
    final docRef = _templatesCollection.doc();
    final newTemplate = template.copyWith(
      id: docRef.id,
      userId: _userId!,
      createdAt: DateTime.now(),
    );

    await docRef.set(newTemplate.toFirestore());
    return docRef.id;
  }

  Future<void> updateTemplate(WorkoutTemplate template) async {
    await _templatesCollection.doc(template.id).update(template.toFirestore());
  }

  Future<void> deleteTemplate(String templateId) async {
    await _templatesCollection.doc(templateId).delete();
  }

  Future<int> getTemplateCount() async {
    final count = await _templatesCollection.count().get();
    return count.count ?? 0;
  }

  // ============ SESSIONS ============

  Stream<List<WorkoutSession>> watchRecentSessions({int limit = 20}) {
    if (_userId == null) return Stream.value([]);

    return _sessionsCollection
        .orderBy('startedAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => WorkoutSession.fromFirestore(doc))
            .toList());
  }

  Future<List<WorkoutSession>> getSessions({int limit = 50}) async {
    if (_userId == null) return [];

    final snapshot = await _sessionsCollection
        .orderBy('startedAt', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs
        .map((doc) => WorkoutSession.fromFirestore(doc))
        .toList();
  }

  Future<WorkoutSession?> getSession(String sessionId) async {
    final doc = await _sessionsCollection.doc(sessionId).get();
    if (!doc.exists) return null;
    return WorkoutSession.fromFirestore(doc);
  }

  Future<WorkoutSession?> getActiveSession() async {
    final snapshot = await _sessionsCollection
        .where('isCompleted', isEqualTo: false)
        .orderBy('startedAt', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    return WorkoutSession.fromFirestore(snapshot.docs.first);
  }

  Future<String> startSession(WorkoutTemplate? template) async {
    final docRef = _sessionsCollection.doc();
    final session = WorkoutSession(
      id: docRef.id,
      userId: _userId!,
      templateId: template?.id,
      name: template?.name ?? 'Quick Workout',
      exercises: template?.exercises ?? [],
      startedAt: DateTime.now(),
      isCompleted: false,
      createdAt: DateTime.now(),
    );

    await docRef.set(session.toFirestore());

    // Update template usage
    if (template != null) {
      await _templatesCollection.doc(template.id).update({
        'timesUsed': FieldValue.increment(1),
        'lastUsed': FieldValue.serverTimestamp(),
      });
    }

    return docRef.id;
  }

  Future<void> updateSession(WorkoutSession session) async {
    await _sessionsCollection.doc(session.id).update(session.toFirestore());
  }

  Future<void> completeSession(String sessionId, {String? notes, int? overallRpe}) async {
    final session = await getSession(sessionId);
    if (session == null) return;

    final duration = session.startedAt != null
        ? DateTime.now().difference(session.startedAt!).inMinutes
        : 0;

    await _sessionsCollection.doc(sessionId).update({
      'isCompleted': true,
      'completedAt': FieldValue.serverTimestamp(),
      'durationMinutes': duration,
      'totalVolume': session.calculatedVolume,
      'notes': notes,
      'overallRpe': overallRpe,
    });
  }

  Future<void> deleteSession(String sessionId) async {
    await _sessionsCollection.doc(sessionId).delete();
  }

  // ============ EXERCISE LOGGING ============

  Future<void> logSet(
    String sessionId,
    int exerciseIndex,
    ExerciseSet set,
  ) async {
    final session = await getSession(sessionId);
    if (session == null) return;

    final exercises = List<WorkoutExercise>.from(session.exercises);
    if (exerciseIndex >= exercises.length) return;

    final exercise = exercises[exerciseIndex];
    final sets = List<ExerciseSet>.from(exercise.sets);

    // Find and update the set
    if (set.setNumber <= sets.length) {
      sets[set.setNumber - 1] = set;
    } else {
      sets.add(set);
    }

    exercises[exerciseIndex] = exercise.copyWith(sets: sets);

    await _sessionsCollection.doc(sessionId).update({
      'exercises': exercises.map((e) => e.toJson()).toList(),
    });
  }

  Future<void> addExerciseToSession(
    String sessionId,
    WorkoutExercise exercise,
  ) async {
    final session = await getSession(sessionId);
    if (session == null) return;

    final exercises = [...session.exercises, exercise];

    await _sessionsCollection.doc(sessionId).update({
      'exercises': exercises.map((e) => e.toJson()).toList(),
    });
  }

  // ============ STATS & PROGRESS ============

  Future<GymStats> getGymStats() async {
    final sessions = await getSessions(limit: 100);
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final monthStart = DateTime(now.year, now.month, 1);

    int sessionsThisWeek = 0;
    int sessionsThisMonth = 0;
    double totalVolume = 0;
    double weeklyVolume = 0;
    final personalBests = <String, double>{};
    final weeklyHistory = <double>[];

    // Calculate current streak
    int currentStreak = 0;
    DateTime checkDate = DateTime.now();
    final sessionDates = sessions
        .where((s) => s.isCompleted && s.completedAt != null)
        .map((s) => DateFormat('yyyy-MM-dd').format(s.completedAt!))
        .toSet();

    for (int i = 0; i < 365; i++) {
      final dateStr = DateFormat('yyyy-MM-dd').format(checkDate);
      if (sessionDates.contains(dateStr)) {
        currentStreak++;
      } else if (i > 0) {
        break;
      }
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    for (final session in sessions) {
      if (!session.isCompleted) continue;

      totalVolume += session.totalVolume;

      if (session.completedAt?.isAfter(weekStart) == true) {
        sessionsThisWeek++;
        weeklyVolume += session.totalVolume;
      }

      if (session.completedAt?.isAfter(monthStart) == true) {
        sessionsThisMonth++;
      }

      // Track personal bests
      for (final exercise in session.exercises) {
        final maxWeight = exercise.sets
            .where((s) => s.isCompleted && !s.isWarmup)
            .fold(0.0, (max, s) => s.weight > max ? s.weight : max);

        if (maxWeight > (personalBests[exercise.exerciseId] ?? 0)) {
          personalBests[exercise.exerciseId] = maxWeight;
        }
      }
    }

    // Calculate weekly volume history (last 12 weeks)
    for (int week = 11; week >= 0; week--) {
      final weekStart = now.subtract(Duration(days: now.weekday - 1 + (week * 7)));
      final weekEnd = weekStart.add(const Duration(days: 7));

      final weekVolume = sessions
          .where((s) =>
              s.isCompleted &&
              s.completedAt != null &&
              s.completedAt!.isAfter(weekStart) &&
              s.completedAt!.isBefore(weekEnd))
          .fold(0.0, (sum, s) => sum + s.totalVolume);

      weeklyHistory.add(weekVolume);
    }

    return GymStats(
      totalSessions: sessions.where((s) => s.isCompleted).length,
      sessionsThisWeek: sessionsThisWeek,
      sessionsThisMonth: sessionsThisMonth,
      currentStreak: currentStreak,
      bestStreak: currentStreak, // Would need historical data for actual best
      totalVolume: totalVolume,
      weeklyVolume: weeklyVolume,
      personalBests: personalBests,
      weeklyVolumeHistory: weeklyHistory.reversed.toList(),
    );
  }

  Future<ExerciseProgress> getExerciseProgress(String exerciseId) async {
    final sessions = await getSessions(limit: 100);
    final entries = <ProgressEntry>[];

    for (final session in sessions) {
      if (!session.isCompleted || session.completedAt == null) continue;

      final exercise = session.exercises
          .where((e) => e.exerciseId == exerciseId)
          .firstOrNull;

      if (exercise == null) continue;

      final completedSets = exercise.sets.where((s) => s.isCompleted && !s.isWarmup);
      if (completedSets.isEmpty) continue;

      final maxWeight = completedSets.fold(0.0, (max, s) => s.weight > max ? s.weight : max);
      final maxReps = completedSets.fold(0, (max, s) => s.reps > max ? s.reps : max);

      entries.add(ProgressEntry(
        date: session.completedAt,
        maxWeight: maxWeight,
        maxReps: maxReps,
        volume: exercise.totalVolume,
      ));
    }

    return ExerciseProgress(
      exerciseId: exerciseId,
      exerciseName: entries.isNotEmpty
          ? sessions.first.exercises
                  .where((e) => e.exerciseId == exerciseId)
                  .firstOrNull
                  ?.exerciseName ??
              exerciseId
          : exerciseId,
      entries: entries,
    );
  }
}
