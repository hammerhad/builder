import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/models/models.dart';
import 'auth_repository.dart';

final businessRepositoryProvider = Provider<BusinessRepository>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  return BusinessRepository(FirebaseFirestore.instance, authRepo);
});

final currentWeekKPIProvider = StreamProvider<WeeklyKPI?>((ref) {
  return ref.watch(businessRepositoryProvider).watchCurrentWeekKPI();
});

final leadsProvider = StreamProvider<List<Lead>>((ref) {
  return ref.watch(businessRepositoryProvider).watchLeads();
});

class BusinessRepository {
  final FirebaseFirestore _firestore;
  final AuthRepository _authRepo;

  BusinessRepository(this._firestore, this._authRepo);

  String? get _userId => _authRepo.currentUserId;

  CollectionReference<Map<String, dynamic>> get _kpisCollection {
    if (_userId == null) throw Exception('User not authenticated');
    return _firestore.collection('users').doc(_userId).collection('kpis');
  }

  CollectionReference<Map<String, dynamic>> get _leadsCollection {
    if (_userId == null) throw Exception('User not authenticated');
    return _firestore.collection('users').doc(_userId).collection('leads');
  }

  CollectionReference<Map<String, dynamic>> get _followUpsCollection {
    if (_userId == null) throw Exception('User not authenticated');
    return _firestore.collection('users').doc(_userId).collection('followUps');
  }

  // ============ HELPERS ============

  String _getCurrentWeekId() {
    final now = DateTime.now();
    final weekNumber = _getWeekNumber(now);
    return '${now.year}-W${weekNumber.toString().padLeft(2, '0')}';
  }

  int _getWeekNumber(DateTime date) {
    final firstDayOfYear = DateTime(date.year, 1, 1);
    final daysSinceFirst = date.difference(firstDayOfYear).inDays;
    return ((daysSinceFirst + firstDayOfYear.weekday - 1) / 7).ceil();
  }

  DateTime _getWeekStart(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  DateTime _getWeekEnd(DateTime date) {
    return _getWeekStart(date).add(const Duration(days: 6));
  }

  // ============ KPIs ============

  Stream<WeeklyKPI?> watchCurrentWeekKPI() {
    if (_userId == null) return Stream.value(null);

    final weekId = _getCurrentWeekId();
    return _kpisCollection.doc(weekId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return WeeklyKPI.fromFirestore(doc);
    });
  }

  Future<WeeklyKPI?> getCurrentWeekKPI() async {
    final weekId = _getCurrentWeekId();
    final doc = await _kpisCollection.doc(weekId).get();
    if (!doc.exists) return null;
    return WeeklyKPI.fromFirestore(doc);
  }

  Future<WeeklyKPI?> getKPI(String weekId) async {
    final doc = await _kpisCollection.doc(weekId).get();
    if (!doc.exists) return null;
    return WeeklyKPI.fromFirestore(doc);
  }

  Future<List<WeeklyKPI>> getKPIHistory({int weeks = 12}) async {
    final kpis = <WeeklyKPI>[];
    final now = DateTime.now();

    for (int i = 0; i < weeks; i++) {
      final date = now.subtract(Duration(days: i * 7));
      final weekNumber = _getWeekNumber(date);
      final weekId = '${date.year}-W${weekNumber.toString().padLeft(2, '0')}';

      final kpi = await getKPI(weekId);
      if (kpi != null) {
        kpis.add(kpi);
      }
    }

    return kpis;
  }

  Future<WeeklyKPI> createOrGetCurrentWeekKPI() async {
    final weekId = _getCurrentWeekId();
    var kpi = await getKPI(weekId);

    if (kpi != null) return kpi;

    final now = DateTime.now();
    final weekStart = _getWeekStart(now);
    final weekEnd = _getWeekEnd(now);

    kpi = WeeklyKPI(
      id: weekId,
      userId: _userId!,
      weekStart: DateFormat('yyyy-MM-dd').format(weekStart),
      weekEnd: DateFormat('yyyy-MM-dd').format(weekEnd),
      // Default targets
      salesCallsTarget: 10,
      outreachTarget: 20,
      contentTarget: 5,
      shippedTarget: 3,
      meetingsTarget: 5,
      createdAt: DateTime.now(),
    );

    await _kpisCollection.doc(weekId).set(kpi.toFirestore());
    return kpi;
  }

  Future<void> updateKPI(WeeklyKPI kpi) async {
    final executionScore = kpi.calculateExecutionScore();
    await _kpisCollection.doc(kpi.id).update({
      ...kpi.toFirestore(),
      'executionScore': executionScore,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateKPIField(String field, dynamic value) async {
    final kpi = await createOrGetCurrentWeekKPI();
    await _kpisCollection.doc(kpi.id).update({
      field: value,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Recalculate execution score
    final updatedKPI = await getKPI(kpi.id);
    if (updatedKPI != null) {
      final executionScore = updatedKPI.calculateExecutionScore();
      await _kpisCollection.doc(kpi.id).update({
        'executionScore': executionScore,
      });
    }
  }

  Future<void> incrementKPI(String field, {int amount = 1}) async {
    final kpi = await createOrGetCurrentWeekKPI();
    await _kpisCollection.doc(kpi.id).update({
      field: FieldValue.increment(amount),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Recalculate execution score
    final updatedKPI = await getKPI(kpi.id);
    if (updatedKPI != null) {
      final executionScore = updatedKPI.calculateExecutionScore();
      await _kpisCollection.doc(kpi.id).update({
        'executionScore': executionScore,
      });
    }
  }

  // ============ LEADS ============

  Stream<List<Lead>> watchLeads() {
    if (_userId == null) return Stream.value([]);

    return _leadsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Lead.fromFirestore(doc)).toList());
  }

  Future<List<Lead>> getLeads() async {
    if (_userId == null) return [];

    final snapshot = await _leadsCollection
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => Lead.fromFirestore(doc)).toList();
  }

  Future<List<Lead>> getLeadsNeedingFollowUp() async {
    if (_userId == null) return [];

    final now = DateTime.now();
    final snapshot = await _leadsCollection
        .where('nextFollowUp', isLessThanOrEqualTo: Timestamp.fromDate(now))
        .get();

    return snapshot.docs.map((doc) => Lead.fromFirestore(doc)).toList();
  }

  Future<String> createLead(Lead lead) async {
    final docRef = _leadsCollection.doc();
    final newLead = lead.copyWith(
      id: docRef.id,
      userId: _userId!,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await docRef.set(newLead.toFirestore());

    // Increment leads KPI
    await incrementKPI('newLeads');

    return docRef.id;
  }

  Future<void> updateLead(Lead lead) async {
    await _leadsCollection.doc(lead.id).update({
      ...lead.toFirestore(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateLeadStatus(String leadId, String status) async {
    await _leadsCollection.doc(leadId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Track conversion
    if (status == 'closed') {
      await incrementKPI('conversions');
    }
  }

  Future<void> deleteLead(String leadId) async {
    await _leadsCollection.doc(leadId).delete();

    // Delete associated follow-ups
    final followUps = await _followUpsCollection
        .where('leadId', isEqualTo: leadId)
        .get();

    for (final doc in followUps.docs) {
      await doc.reference.delete();
    }
  }

  // ============ FOLLOW-UPS ============

  Stream<List<FollowUpTask>> watchFollowUps() {
    if (_userId == null) return Stream.value([]);

    return _followUpsCollection
        .where('isCompleted', isEqualTo: false)
        .orderBy('dueDate')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => FollowUpTask.fromFirestore(doc)).toList());
  }

  Future<List<FollowUpTask>> getTodayFollowUps() async {
    if (_userId == null) return [];

    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final snapshot = await _followUpsCollection
        .where('isCompleted', isEqualTo: false)
        .where('dueDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('dueDate', isLessThan: Timestamp.fromDate(endOfDay))
        .get();

    return snapshot.docs.map((doc) => FollowUpTask.fromFirestore(doc)).toList();
  }

  Future<String> createFollowUp(FollowUpTask task) async {
    final docRef = _followUpsCollection.doc();
    final newTask = task.copyWith(
      id: docRef.id,
      userId: _userId!,
      createdAt: DateTime.now(),
    );

    await docRef.set(newTask.toFirestore());
    return docRef.id;
  }

  Future<void> completeFollowUp(String taskId) async {
    final task = await _followUpsCollection.doc(taskId).get();
    if (!task.exists) return;

    final followUp = FollowUpTask.fromFirestore(task);

    await _followUpsCollection.doc(taskId).update({
      'isCompleted': true,
      'completedAt': FieldValue.serverTimestamp(),
    });

    // Update lead's lastContacted
    await _leadsCollection.doc(followUp.leadId).update({
      'lastContacted': FieldValue.serverTimestamp(),
    });

    // Track appropriate KPI based on action
    switch (followUp.action.toLowerCase()) {
      case 'call':
        await incrementKPI('salesCalls');
        break;
      case 'email':
      case 'message':
        await incrementKPI('outreachMessages');
        break;
      case 'meeting':
        await incrementKPI('meetingsHeld');
        break;
    }
  }

  Future<void> deleteFollowUp(String taskId) async {
    await _followUpsCollection.doc(taskId).delete();
  }

  // ============ STATS ============

  Future<BusinessStats> getBusinessStats() async {
    final kpis = await getKPIHistory(weeks: 12);
    final leads = await getLeads();

    double totalRevenue = 0;
    double monthlyRevenue = 0;
    double weeklyRevenue = 0;
    final revenueHistory = <double>[];
    final executionHistory = <double>[];

    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final weekStart = _getWeekStart(now);

    for (final kpi in kpis) {
      totalRevenue += kpi.revenue;
      revenueHistory.add(kpi.revenue);
      executionHistory.add(kpi.executionScore);

      final kpiWeekStart = DateTime.parse(kpi.weekStart);
      if (kpiWeekStart.isAfter(monthStart)) {
        monthlyRevenue += kpi.revenue;
      }
      if (kpiWeekStart.isAfter(weekStart.subtract(const Duration(days: 1)))) {
        weeklyRevenue += kpi.revenue;
      }
    }

    final avgExecutionScore = executionHistory.isEmpty
        ? 0.0
        : executionHistory.reduce((a, b) => a + b) / executionHistory.length;

    final activeLeads = leads
        .where((l) => l.status != 'closed' && l.status != 'lost')
        .length;

    return BusinessStats(
      totalRevenue: totalRevenue,
      monthlyRevenue: monthlyRevenue,
      weeklyRevenue: weeklyRevenue,
      totalLeads: leads.length,
      activeLeads: activeLeads,
      avgExecutionScore: avgExecutionScore,
      weeklyExecutionHistory: executionHistory.reversed.toList(),
      revenueHistory: revenueHistory.reversed.toList(),
    );
  }
}
