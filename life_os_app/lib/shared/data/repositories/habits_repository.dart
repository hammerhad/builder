import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:rxdart/rxdart.dart';
import '../../domain/models/models.dart';
import 'auth_repository.dart';

final habitsRepositoryProvider = Provider<HabitsRepository>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  return HabitsRepository(FirebaseFirestore.instance, authRepo);
});

final habitsStreamProvider = StreamProvider<List<HabitModel>>((ref) {
  return ref.watch(habitsRepositoryProvider).watchHabits();
});

final habitLogsForMonthProvider =
    StreamProvider.family<Map<String, HabitLog>, String>((ref, month) {
  return ref.watch(habitsRepositoryProvider).watchLogsForMonth(month);
});

class HabitsRepository {
  final FirebaseFirestore _firestore;
  final AuthRepository _authRepo;

  HabitsRepository(this._firestore, this._authRepo);

  String? get _userId => _authRepo.currentUserId;

  CollectionReference<Map<String, dynamic>> get _habitsCollection {
    if (_userId == null) throw Exception('User not authenticated');
    return _firestore.collection('users').doc(_userId).collection('habits');
  }

  CollectionReference<Map<String, dynamic>> get _logsCollection {
    if (_userId == null) throw Exception('User not authenticated');
    return _firestore.collection('users').doc(_userId).collection('habitLogs');
  }

  // ============ HABITS CRUD ============

  Stream<List<HabitModel>> watchHabits() {
    if (_userId == null) return Stream.value([]);

    return _habitsCollection
        .where('isActive', isEqualTo: true)
        .orderBy('sortOrder')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => HabitModel.fromFirestore(doc)).toList());
  }

  Future<List<HabitModel>> getHabits() async {
    if (_userId == null) return [];

    final snapshot = await _habitsCollection
        .where('isActive', isEqualTo: true)
        .orderBy('sortOrder')
        .get();

    return snapshot.docs.map((doc) => HabitModel.fromFirestore(doc)).toList();
  }

  Future<HabitModel?> getHabit(String habitId) async {
    final doc = await _habitsCollection.doc(habitId).get();
    if (!doc.exists) return null;
    return HabitModel.fromFirestore(doc);
  }

  Future<String> createHabit(HabitModel habit) async {
    // Get next sort order
    final habitsCount = await _habitsCollection.count().get();
    final sortOrder = habitsCount.count ?? 0;

    final docRef = _habitsCollection.doc();
    final newHabit = habit.copyWith(
      id: docRef.id,
      userId: _userId!,
      sortOrder: sortOrder,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await docRef.set(newHabit.toFirestore());
    return docRef.id;
  }

  Future<void> updateHabit(HabitModel habit) async {
    await _habitsCollection.doc(habit.id).update({
      ...habit.toFirestore(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteHabit(String habitId) async {
    // Soft delete - just mark as inactive
    await _habitsCollection.doc(habitId).update({
      'isActive': false,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> reorderHabits(List<String> habitIds) async {
    final batch = _firestore.batch();

    for (var i = 0; i < habitIds.length; i++) {
      batch.update(_habitsCollection.doc(habitIds[i]), {'sortOrder': i});
    }

    await batch.commit();
  }

  // ============ HABIT LOGS ============

  Stream<Map<String, HabitLog>> watchLogsForMonth(String month) {
    if (_userId == null) return Stream.value({});

    // month format: yyyy-MM
    final startDate = '$month-01';
    final endDate = '$month-31';

    return _logsCollection
        .where('date', isGreaterThanOrEqualTo: startDate)
        .where('date', isLessThanOrEqualTo: endDate)
        .snapshots()
        .map((snapshot) {
      final logs = <String, HabitLog>{};
      for (final doc in snapshot.docs) {
        final log = HabitLog.fromFirestore(doc);
        logs[log.id] = log;
      }
      return logs;
    });
  }

  Future<Map<String, HabitLog>> getLogsForDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final startStr = DateFormat('yyyy-MM-dd').format(start);
    final endStr = DateFormat('yyyy-MM-dd').format(end);

    final snapshot = await _logsCollection
        .where('date', isGreaterThanOrEqualTo: startStr)
        .where('date', isLessThanOrEqualTo: endStr)
        .get();

    final logs = <String, HabitLog>{};
    for (final doc in snapshot.docs) {
      final log = HabitLog.fromFirestore(doc);
      logs[log.id] = log;
    }
    return logs;
  }

  Future<HabitLog?> getLog(String date, String habitId) async {
    final logId = '${date}_$habitId';
    final doc = await _logsCollection.doc(logId).get();
    if (!doc.exists) return null;
    return HabitLog.fromFirestore(doc);
  }

  Future<void> toggleHabit(
    String habitId,
    String date, {
    bool? completed,
    int? value,
  }) async {
    final logId = '${date}_$habitId';
    final existingLog = await getLog(date, habitId);

    if (existingLog == null) {
      // Create new log
      final newLog = HabitLog(
        id: logId,
        habitId: habitId,
        userId: _userId!,
        date: date,
        completed: completed ?? true,
        value: value ?? 1,
        completedAt: DateTime.now(),
        createdAt: DateTime.now(),
      );

      await _logsCollection.doc(logId).set(newLog.toFirestore());
    } else {
      // Toggle existing log
      final newCompleted = completed ?? !existingLog.completed;
      await _logsCollection.doc(logId).update({
        'completed': newCompleted,
        'value': value ?? (newCompleted ? 1 : 0),
        'completedAt': newCompleted ? FieldValue.serverTimestamp() : null,
      });
    }

    // Update streak
    await _updateStreak(habitId);
  }

  Future<void> updateLogValue(String date, String habitId, int value) async {
    final logId = '${date}_$habitId';
    final existingLog = await getLog(date, habitId);

    if (existingLog == null) {
      final newLog = HabitLog(
        id: logId,
        habitId: habitId,
        userId: _userId!,
        date: date,
        completed: value > 0,
        value: value,
        completedAt: value > 0 ? DateTime.now() : null,
        createdAt: DateTime.now(),
      );

      await _logsCollection.doc(logId).set(newLog.toFirestore());
    } else {
      await _logsCollection.doc(logId).update({
        'value': value,
        'completed': value > 0,
        'completedAt': value > 0 ? FieldValue.serverTimestamp() : null,
      });
    }
  }

  // ============ STREAKS ============

  Future<void> _updateStreak(String habitId) async {
    final habit = await getHabit(habitId);
    if (habit == null) return;

    int currentStreak = 0;
    DateTime checkDate = DateTime.now();

    // Count backwards from today
    for (int i = 0; i < 365; i++) {
      final dateStr = DateFormat('yyyy-MM-dd').format(checkDate);
      final log = await getLog(dateStr, habitId);

      // Check if this day was scheduled
      final isScheduled = habit.isScheduledForDay(checkDate.weekday);

      if (isScheduled) {
        if (log?.completed == true || log?.usedStreakFreeze == true) {
          currentStreak++;
        } else if (i > 0) {
          // Only break streak if it's not today (allow today to be incomplete)
          break;
        }
      }

      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    // Update habit with new streak
    final bestStreak = currentStreak > habit.bestStreak ? currentStreak : habit.bestStreak;

    await _habitsCollection.doc(habitId).update({
      'currentStreak': currentStreak,
      'bestStreak': bestStreak,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> useStreakFreeze(String habitId, String date) async {
    final logId = '${date}_$habitId';
    final habit = await getHabit(habitId);

    if (habit == null || habit.streakFreezes <= 0) {
      throw Exception('No streak freezes available');
    }

    // Create/update log with streak freeze
    await _logsCollection.doc(logId).set({
      'habitId': habitId,
      'userId': _userId,
      'date': date,
      'completed': false,
      'usedStreakFreeze': true,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // Decrement streak freezes
    await _habitsCollection.doc(habitId).update({
      'streakFreezes': FieldValue.increment(-1),
    });
  }

  // ============ STATS ============

  Future<HabitStats> getHabitStats(String habitId) async {
    final habit = await getHabit(habitId);
    if (habit == null) {
      return HabitStats(habitId: habitId);
    }

    // Get all logs for this habit
    final snapshot = await _logsCollection
        .where('habitId', isEqualTo: habitId)
        .orderBy('date', descending: true)
        .get();

    final logs = snapshot.docs.map((doc) => HabitLog.fromFirestore(doc)).toList();

    int totalCompletions = 0;
    int totalValue = 0;
    final weekdayCompletions = <String, int>{};
    final monthlyData = <String, MonthlyStats>{};

    for (final log in logs) {
      if (log.completed) {
        totalCompletions++;
        totalValue += log.value;

        // Parse date for weekday
        final date = DateTime.parse(log.date);
        final weekday = date.weekday.toString();
        weekdayCompletions[weekday] = (weekdayCompletions[weekday] ?? 0) + 1;

        // Monthly stats
        final month = log.date.substring(0, 7);
        final existing = monthlyData[month];
        monthlyData[month] = MonthlyStats(
          month: month,
          completions: (existing?.completions ?? 0) + 1,
          scheduled: existing?.scheduled ?? 0,
          rate: 0,
        );
      }
    }

    final monthlyStats = monthlyData.values.toList()
      ..sort((a, b) => b.month.compareTo(a.month));

    return HabitStats(
      habitId: habitId,
      totalCompletions: totalCompletions,
      totalDaysTracked: logs.length,
      completionRate: logs.isEmpty ? 0 : totalCompletions / logs.length,
      currentStreak: habit.currentStreak,
      bestStreak: habit.bestStreak,
      totalValue: totalValue,
      weekdayCompletions: weekdayCompletions,
      monthlyStats: monthlyStats.take(12).toList(),
    );
  }

  Future<double> getTodayCompletionRate() async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final weekday = DateTime.now().weekday;

    final habits = await getHabits();
    if (habits.isEmpty) return 0;

    final scheduledHabits = habits.where((h) => h.isScheduledForDay(weekday)).toList();
    if (scheduledHabits.isEmpty) return 1.0;

    int completed = 0;
    for (final habit in scheduledHabits) {
      final log = await getLog(today, habit.id);
      if (log?.completed == true) completed++;
    }

    return completed / scheduledHabits.length;
  }

  Future<List<double>> getWeeklyCompletionRates() async {
    final rates = <double>[];
    final today = DateTime.now();

    for (int i = 6; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      final weekday = date.weekday;

      final habits = await getHabits();
      final scheduledHabits = habits.where((h) => h.isScheduledForDay(weekday)).toList();

      if (scheduledHabits.isEmpty) {
        rates.add(1.0);
        continue;
      }

      int completed = 0;
      for (final habit in scheduledHabits) {
        final log = await getLog(dateStr, habit.id);
        if (log?.completed == true) completed++;
      }

      rates.add(completed / scheduledHabits.length);
    }

    return rates;
  }
}
