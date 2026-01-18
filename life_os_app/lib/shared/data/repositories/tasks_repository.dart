import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/models/models.dart';
import 'auth_repository.dart';

final tasksRepositoryProvider = Provider<TasksRepository>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  return TasksRepository(FirebaseFirestore.instance, authRepo);
});

final tasksStreamProvider = StreamProvider<List<TaskModel>>((ref) {
  return ref.watch(tasksRepositoryProvider).watchTasks();
});

final tasksByLaneProvider =
    StreamProvider.family<List<TaskModel>, TaskLane>((ref, lane) {
  return ref.watch(tasksRepositoryProvider).watchTasksByLane(lane);
});

class TasksRepository {
  final FirebaseFirestore _firestore;
  final AuthRepository _authRepo;

  TasksRepository(this._firestore, this._authRepo);

  String? get _userId => _authRepo.currentUserId;

  CollectionReference<Map<String, dynamic>> get _tasksCollection {
    if (_userId == null) throw Exception('User not authenticated');
    return _firestore.collection('users').doc(_userId).collection('tasks');
  }

  // ============ TASKS CRUD ============

  Stream<List<TaskModel>> watchTasks() {
    if (_userId == null) return Stream.value([]);

    return _tasksCollection
        .where('isCompleted', isEqualTo: false)
        .orderBy('sortOrder')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => TaskModel.fromFirestore(doc)).toList());
  }

  Stream<List<TaskModel>> watchTasksByLane(TaskLane lane) {
    if (_userId == null) return Stream.value([]);

    return _tasksCollection
        .where('lane', isEqualTo: lane.name)
        .where('isCompleted', isEqualTo: lane != TaskLane.done)
        .orderBy('sortOrder')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => TaskModel.fromFirestore(doc)).toList());
  }

  Stream<List<TaskModel>> watchTodayTasks() {
    if (_userId == null) return Stream.value([]);

    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    return _tasksCollection
        .where('isCompleted', isEqualTo: false)
        .snapshots()
        .map((snapshot) {
      final tasks = snapshot.docs.map((doc) => TaskModel.fromFirestore(doc)).toList();

      // Filter for today's tasks or tasks in "now" lane
      return tasks.where((task) {
        if (task.lane == TaskLane.now) return true;
        if (task.scheduledDate != null) {
          final scheduled = DateFormat('yyyy-MM-dd').format(task.scheduledDate!);
          return scheduled == today;
        }
        return false;
      }).toList();
    });
  }

  Future<List<TaskModel>> getTasks({bool includeCompleted = false}) async {
    if (_userId == null) return [];

    Query<Map<String, dynamic>> query = _tasksCollection;

    if (!includeCompleted) {
      query = query.where('isCompleted', isEqualTo: false);
    }

    final snapshot = await query.orderBy('sortOrder').get();
    return snapshot.docs.map((doc) => TaskModel.fromFirestore(doc)).toList();
  }

  Future<TaskModel?> getTask(String taskId) async {
    final doc = await _tasksCollection.doc(taskId).get();
    if (!doc.exists) return null;
    return TaskModel.fromFirestore(doc);
  }

  Future<String> createTask(TaskModel task) async {
    // Get next sort order for this lane
    final laneTasks = await _tasksCollection
        .where('lane', isEqualTo: task.lane.name)
        .where('isCompleted', isEqualTo: false)
        .get();

    final sortOrder = laneTasks.docs.length;

    final docRef = _tasksCollection.doc();
    final newTask = task.copyWith(
      id: docRef.id,
      userId: _userId!,
      sortOrder: sortOrder,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await docRef.set(newTask.toFirestore());
    return docRef.id;
  }

  Future<void> updateTask(TaskModel task) async {
    await _tasksCollection.doc(task.id).update({
      ...task.toFirestore(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteTask(String taskId) async {
    await _tasksCollection.doc(taskId).delete();
  }

  Future<void> completeTask(String taskId) async {
    await _tasksCollection.doc(taskId).update({
      'isCompleted': true,
      'lane': TaskLane.done.name,
      'completedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> uncompleteTask(String taskId) async {
    await _tasksCollection.doc(taskId).update({
      'isCompleted': false,
      'lane': TaskLane.now.name,
      'completedAt': null,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> moveTask(String taskId, TaskLane newLane, int newIndex) async {
    final task = await getTask(taskId);
    if (task == null) return;

    // Update the moved task
    await _tasksCollection.doc(taskId).update({
      'lane': newLane.name,
      'sortOrder': newIndex,
      'isCompleted': newLane == TaskLane.done,
      'completedAt': newLane == TaskLane.done ? FieldValue.serverTimestamp() : null,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Reorder other tasks in the target lane
    final laneTasks = await _tasksCollection
        .where('lane', isEqualTo: newLane.name)
        .where(FieldPath.documentId, isNotEqualTo: taskId)
        .orderBy(FieldPath.documentId)
        .orderBy('sortOrder')
        .get();

    final batch = _firestore.batch();
    int currentIndex = 0;

    for (final doc in laneTasks.docs) {
      if (currentIndex == newIndex) currentIndex++;
      batch.update(doc.reference, {'sortOrder': currentIndex});
      currentIndex++;
    }

    await batch.commit();
  }

  Future<void> reorderTasks(TaskLane lane, List<String> taskIds) async {
    final batch = _firestore.batch();

    for (var i = 0; i < taskIds.length; i++) {
      batch.update(_tasksCollection.doc(taskIds[i]), {'sortOrder': i});
    }

    await batch.commit();
  }

  // ============ STATS ============

  Future<TaskStats> getTaskStats() async {
    final allTasks = await getTasks(includeCompleted: true);
    final now = DateTime.now();
    final today = DateFormat('yyyy-MM-dd').format(now);
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final monthStart = DateTime(now.year, now.month, 1);

    int completedToday = 0;
    int completedThisWeek = 0;
    int completedThisMonth = 0;
    int overdue = 0;
    final byCategory = <String, int>{};
    final byPriority = <String, int>{};

    for (final task in allTasks) {
      // Count completions
      if (task.completedAt != null) {
        final completedDate = DateFormat('yyyy-MM-dd').format(task.completedAt!);
        if (completedDate == today) completedToday++;
        if (task.completedAt!.isAfter(weekStart)) completedThisWeek++;
        if (task.completedAt!.isAfter(monthStart)) completedThisMonth++;
      }

      // Count overdue
      if (task.isOverdue) overdue++;

      // By category
      if (task.category != null) {
        byCategory[task.category!] = (byCategory[task.category!] ?? 0) + 1;
      }

      // By priority
      byPriority[task.priority.name] = (byPriority[task.priority.name] ?? 0) + 1;
    }

    return TaskStats(
      totalTasks: allTasks.length,
      completedToday: completedToday,
      completedThisWeek: completedThisWeek,
      completedThisMonth: completedThisMonth,
      overdue: overdue,
      byCategory: byCategory,
      byPriority: byPriority,
    );
  }

  Future<int> getTasksCreatedThisMonth() async {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);

    final snapshot = await _tasksCollection
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(monthStart))
        .count()
        .get();

    return snapshot.count ?? 0;
  }

  // ============ SUGGESTED TASKS ============

  Future<List<TaskModel>> getSuggestedTasks() async {
    final tasks = await getTasks();
    final now = DateTime.now();

    // Sort by priority and urgency
    tasks.sort((a, b) {
      // Overdue first
      if (a.isOverdue && !b.isOverdue) return -1;
      if (!a.isOverdue && b.isOverdue) return 1;

      // Then by priority
      final priorityCompare = b.priorityValue.compareTo(a.priorityValue);
      if (priorityCompare != 0) return priorityCompare;

      // Then by due date
      if (a.dueDate != null && b.dueDate != null) {
        return a.dueDate!.compareTo(b.dueDate!);
      }

      return 0;
    });

    // Return top 3 tasks in "now" or "next" lanes
    return tasks
        .where((t) => t.lane == TaskLane.now || t.lane == TaskLane.next)
        .take(3)
        .toList();
  }
}
