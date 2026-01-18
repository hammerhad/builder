import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/models/models.dart';
import 'auth_repository.dart';
import 'habits_repository.dart';

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  final habitsRepo = ref.watch(habitsRepositoryProvider);
  return JournalRepository(FirebaseFirestore.instance, authRepo, habitsRepo);
});

final todayMoodProvider = FutureProvider<MoodEntry?>((ref) {
  return ref.watch(journalRepositoryProvider).getTodayMood();
});

final moodHistoryProvider = StreamProvider<List<MoodEntry>>((ref) {
  return ref.watch(journalRepositoryProvider).watchMoodHistory();
});

final journalEntriesProvider = StreamProvider<List<JournalEntry>>((ref) {
  return ref.watch(journalRepositoryProvider).watchJournalEntries();
});

class JournalRepository {
  final FirebaseFirestore _firestore;
  final AuthRepository _authRepo;
  final HabitsRepository _habitsRepo;

  JournalRepository(this._firestore, this._authRepo, this._habitsRepo);

  String? get _userId => _authRepo.currentUserId;

  CollectionReference<Map<String, dynamic>> get _moodCollection {
    if (_userId == null) throw Exception('User not authenticated');
    return _firestore.collection('users').doc(_userId).collection('mood');
  }

  CollectionReference<Map<String, dynamic>> get _journalCollection {
    if (_userId == null) throw Exception('User not authenticated');
    return _firestore.collection('users').doc(_userId).collection('journal');
  }

  // ============ MOOD ENTRIES ============

  Stream<List<MoodEntry>> watchMoodHistory({int days = 30}) {
    if (_userId == null) return Stream.value([]);

    final startDate = DateTime.now().subtract(Duration(days: days));
    final startStr = DateFormat('yyyy-MM-dd').format(startDate);

    return _moodCollection
        .where('date', isGreaterThanOrEqualTo: startStr)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => MoodEntry.fromFirestore(doc)).toList());
  }

  Future<MoodEntry?> getTodayMood() async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final doc = await _moodCollection.doc(today).get();
    if (!doc.exists) return null;
    return MoodEntry.fromFirestore(doc);
  }

  Future<MoodEntry?> getMood(String date) async {
    final doc = await _moodCollection.doc(date).get();
    if (!doc.exists) return null;
    return MoodEntry.fromFirestore(doc);
  }

  Future<void> saveMoodEntry(MoodEntry entry) async {
    await _moodCollection.doc(entry.date).set({
      ...entry.toFirestore(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<bool> hasCheckedInToday() async {
    final mood = await getTodayMood();
    return mood != null;
  }

  // ============ JOURNAL ENTRIES ============

  Stream<List<JournalEntry>> watchJournalEntries({int limit = 50}) {
    if (_userId == null) return Stream.value([]);

    return _journalCollection
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => JournalEntry.fromFirestore(doc)).toList());
  }

  Future<List<JournalEntry>> getJournalEntries({int limit = 50}) async {
    if (_userId == null) return [];

    final snapshot = await _journalCollection
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs.map((doc) => JournalEntry.fromFirestore(doc)).toList();
  }

  Future<JournalEntry?> getJournalEntry(String entryId) async {
    final doc = await _journalCollection.doc(entryId).get();
    if (!doc.exists) return null;
    return JournalEntry.fromFirestore(doc);
  }

  Future<String> createJournalEntry(JournalEntry entry) async {
    final docRef = _journalCollection.doc();
    final newEntry = entry.copyWith(
      id: docRef.id,
      userId: _userId!,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await docRef.set(newEntry.toFirestore());
    return docRef.id;
  }

  Future<void> updateJournalEntry(JournalEntry entry) async {
    await _journalCollection.doc(entry.id).update({
      ...entry.toFirestore(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteJournalEntry(String entryId) async {
    await _journalCollection.doc(entryId).delete();
  }

  Future<void> toggleFavorite(String entryId) async {
    final entry = await getJournalEntry(entryId);
    if (entry == null) return;

    await _journalCollection.doc(entryId).update({
      'isFavorite': !entry.isFavorite,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ============ STATS & INSIGHTS ============

  Future<MoodStats> getMoodStats() async {
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));
    final startStr = DateFormat('yyyy-MM-dd').format(thirtyDaysAgo);

    final snapshot = await _moodCollection
        .where('date', isGreaterThanOrEqualTo: startStr)
        .orderBy('date')
        .get();

    final entries = snapshot.docs.map((doc) => MoodEntry.fromFirestore(doc)).toList();

    if (entries.isEmpty) {
      return const MoodStats();
    }

    // Calculate averages
    double totalMood = 0;
    double totalEnergy = 0;
    double totalStress = 0;
    final weekdayMoods = <int, List<int>>{};

    for (final entry in entries) {
      totalMood += entry.mood;
      totalEnergy += entry.energy;
      totalStress += entry.stress;

      final date = DateTime.parse(entry.date);
      weekdayMoods[date.weekday] ??= [];
      weekdayMoods[date.weekday]!.add(entry.mood);
    }

    final avgMood = totalMood / entries.length;
    final avgEnergy = totalEnergy / entries.length;
    final avgStress = totalStress / entries.length;

    // Find best and worst days
    String bestDay = '';
    String worstDay = '';
    double bestAvg = 0;
    double worstAvg = 11;

    final dayNames = ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    weekdayMoods.forEach((weekday, moods) {
      final avg = moods.reduce((a, b) => a + b) / moods.length;
      if (avg > bestAvg) {
        bestAvg = avg;
        bestDay = dayNames[weekday];
      }
      if (avg < worstAvg) {
        worstAvg = avg;
        worstDay = dayNames[weekday];
      }
    });

    // Build correlations
    final correlations = await _buildCorrelations(entries);

    // Daily history
    final dailyHistory = entries
        .map((e) => DailyMoodData(
              date: e.date,
              mood: e.mood,
              energy: e.energy,
              stress: e.stress,
            ))
        .toList();

    return MoodStats(
      avgMood: avgMood,
      avgEnergy: avgEnergy,
      avgStress: avgStress,
      bestDay: bestDay,
      worstDay: worstDay,
      correlations: correlations,
      dailyHistory: dailyHistory,
    );
  }

  Future<List<MoodCorrelation>> _buildCorrelations(List<MoodEntry> moodEntries) async {
    final correlations = <MoodCorrelation>[];

    // Get habit completion data for the same period
    final habitCompletions = <String, bool>{};
    for (final mood in moodEntries) {
      final completionRate = await _habitsRepo.getTodayCompletionRate();
      habitCompletions[mood.date] = completionRate >= 0.8;
    }

    // Calculate mood on days with high habit completion vs low
    final highCompletionMoods = <int>[];
    final lowCompletionMoods = <int>[];

    for (final mood in moodEntries) {
      if (habitCompletions[mood.date] == true) {
        highCompletionMoods.add(mood.mood);
      } else {
        lowCompletionMoods.add(mood.mood);
      }
    }

    if (highCompletionMoods.isNotEmpty && lowCompletionMoods.isNotEmpty) {
      final highAvg = highCompletionMoods.reduce((a, b) => a + b) / highCompletionMoods.length;
      final lowAvg = lowCompletionMoods.reduce((a, b) => a + b) / lowCompletionMoods.length;
      final diff = ((highAvg - lowAvg) / lowAvg * 100).round();

      if (diff.abs() >= 5) {
        correlations.add(MoodCorrelation(
          factor: 'habits_completed',
          description: diff > 0
              ? 'Your mood is $diff% higher on days you complete most habits'
              : 'Completing habits doesn\'t seem to affect your mood',
          correlation: diff / 100,
          isPositive: diff > 0,
        ));
      }
    }

    return correlations;
  }

  Future<List<Insight>> generateInsights() async {
    final insights = <Insight>[];
    final moodStats = await getMoodStats();
    final now = DateTime.now();

    // Best day insight
    if (moodStats.bestDay.isNotEmpty) {
      insights.add(Insight(
        id: 'best_day',
        type: 'pattern',
        title: 'Your Best Day',
        message: '${moodStats.bestDay} tends to be your happiest day. Plan something special!',
        createdAt: now,
      ));
    }

    // Weekend drop insight
    if (moodStats.worstDay == 'Sat' || moodStats.worstDay == 'Sun') {
      insights.add(Insight(
        id: 'weekend_drop',
        type: 'pattern',
        title: 'Weekend Dip',
        message: 'Your mood drops on weekends. Consider adding activities you enjoy.',
        createdAt: now,
      ));
    }

    // Correlations
    for (final correlation in moodStats.correlations) {
      if (correlation.isPositive && correlation.correlation > 0.1) {
        insights.add(Insight(
          id: 'correlation_${correlation.factor}',
          type: 'correlation',
          title: 'Positive Pattern Found',
          message: correlation.description,
          createdAt: now,
        ));
      }
    }

    return insights;
  }
}
