import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../shared/data/repositories/repositories.dart';
import '../../../../shared/domain/models/models.dart';

/// Selected lane provider
final selectedLaneProvider = StateProvider<TaskLane>((ref) => TaskLane.now);

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        ref.read(selectedLaneProvider.notifier).state =
            TaskLane.values[_tabController.index];
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            floating: true,
            pinned: true,
            backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
            title: Text(
              'Tasks',
              style: AppTypography.h4(
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
            actions: [
              AppIconButton(
                icon: Iconsax.add_circle,
                onPressed: () => context.push('/tasks/create'),
              ),
              AppSpacing.hGapSm,
            ],
            bottom: TabBar(
              controller: _tabController,
              isScrollable: false,
              labelColor: AppColors.primary,
              unselectedLabelColor: isDark
                  ? AppColors.darkTextTertiary
                  : AppColors.lightTextTertiary,
              indicatorColor: AppColors.primary,
              indicatorSize: TabBarIndicatorSize.label,
              labelStyle: AppTypography.labelMedium(),
              unselectedLabelStyle: AppTypography.labelMedium(),
              tabs: const [
                Tab(text: 'NOW'),
                Tab(text: 'NEXT'),
                Tab(text: 'LATER'),
                Tab(text: 'DONE'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: TaskLane.values.map((lane) {
            return _TaskLaneView(lane: lane);
          }).toList(),
        ),
      ),
    );
  }
}

class _TaskLaneView extends ConsumerWidget {
  final TaskLane lane;

  const _TaskLaneView({required this.lane});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tasksAsync = ref.watch(tasksByLaneProvider(lane));

    return tasksAsync.when(
      data: (tasks) {
        if (tasks.isEmpty) {
          return EmptyStateCard(
            icon: _getLaneIcon(lane),
            title: _getLaneEmptyTitle(lane),
            message: _getLaneEmptyMessage(lane),
            actionLabel: lane == TaskLane.done ? null : 'Add Task',
            onActionTap: lane == TaskLane.done
                ? null
                : () => context.push('/tasks/create'),
          );
        }

        return ReorderableListView.builder(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.bottomNavHeight + AppSpacing.lg,
          ),
          proxyDecorator: (child, index, animation) {
            return AnimatedBuilder(
              animation: animation,
              builder: (context, child) {
                return Material(
                  color: Colors.transparent,
                  elevation: 8 * animation.value,
                  borderRadius: AppSpacing.borderRadiusLg,
                  child: child,
                );
              },
              child: child,
            );
          },
          onReorder: (oldIndex, newIndex) {
            HapticFeedback.mediumImpact();
            if (newIndex > oldIndex) newIndex--;
            final taskIds = tasks.map((t) => t.id).toList();
            final movedId = taskIds.removeAt(oldIndex);
            taskIds.insert(newIndex, movedId);
            ref.read(tasksRepositoryProvider).reorderTasks(lane, taskIds);
          },
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            return _TaskCard(
              key: ValueKey(task.id),
              task: task,
              index: index,
            );
          },
        );
      },
      loading: () => const Center(child: CustomLoader()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  IconData _getLaneIcon(TaskLane lane) {
    switch (lane) {
      case TaskLane.now:
        return Iconsax.flash_1;
      case TaskLane.next:
        return Iconsax.clock;
      case TaskLane.later:
        return Iconsax.calendar;
      case TaskLane.done:
        return Iconsax.tick_circle;
    }
  }

  String _getLaneEmptyTitle(TaskLane lane) {
    switch (lane) {
      case TaskLane.now:
        return 'Focus mode clear!';
      case TaskLane.next:
        return 'Nothing queued';
      case TaskLane.later:
        return 'No future tasks';
      case TaskLane.done:
        return 'No completed tasks';
    }
  }

  String _getLaneEmptyMessage(TaskLane lane) {
    switch (lane) {
      case TaskLane.now:
        return 'Add tasks you want to tackle today';
      case TaskLane.next:
        return 'Tasks you\'ll do after current ones';
      case TaskLane.later:
        return 'Park ideas and future tasks here';
      case TaskLane.done:
        return 'Completed tasks will appear here';
    }
  }
}

class _TaskCard extends ConsumerWidget {
  final TaskModel task;
  final int index;

  const _TaskCard({
    super.key,
    required this.task,
    required this.index,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Dismissible(
        key: ValueKey(task.id),
        direction: DismissDirection.horizontal,
        background: _buildDismissBackground(
          isDark,
          AppColors.success,
          Iconsax.tick_circle,
          Alignment.centerLeft,
        ),
        secondaryBackground: _buildDismissBackground(
          isDark,
          AppColors.error,
          Iconsax.trash,
          Alignment.centerRight,
        ),
        confirmDismiss: (direction) async {
          if (direction == DismissDirection.startToEnd) {
            // Complete
            HapticFeedback.mediumImpact();
            await ref.read(tasksRepositoryProvider).completeTask(task.id);
            if (context.mounted) {
              AppToast.success(context, 'Task completed!');
            }
            return false;
          } else {
            // Delete
            final confirmed = await AppDialog.show(
              context: context,
              title: 'Delete Task?',
              message: 'This action cannot be undone.',
              confirmLabel: 'Delete',
              isDanger: true,
            );
            if (confirmed == true) {
              HapticFeedback.mediumImpact();
              await ref.read(tasksRepositoryProvider).deleteTask(task.id);
            }
            return false;
          }
        },
        child: AppCard(
          onTap: () => _showTaskDetail(context, ref),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      if (task.isCompleted) {
                        ref.read(tasksRepositoryProvider).uncompleteTask(task.id);
                      } else {
                        ref.read(tasksRepositoryProvider).completeTask(task.id);
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: task.isCompleted
                            ? AppColors.success
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: task.isCompleted
                              ? AppColors.success
                              : (isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder),
                          width: 2,
                        ),
                      ),
                      child: task.isCompleted
                          ? const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
                  AppSpacing.hGapMd,
                  Expanded(
                    child: Text(
                      task.title,
                      style: AppTypography.bodyLarge(
                        color: task.isCompleted
                            ? (isDark
                                ? AppColors.darkTextTertiary
                                : AppColors.lightTextTertiary)
                            : (isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary),
                      ).copyWith(
                        decoration:
                            task.isCompleted ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                  _buildPriorityIndicator(task.priority),
                ],
              ),
              if (task.description != null && task.description!.isNotEmpty) ...[
                AppSpacing.vGapSm,
                Padding(
                  padding: const EdgeInsets.only(left: 36),
                  child: Text(
                    task.description!,
                    style: AppTypography.bodySmall(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              if (task.tags.isNotEmpty || task.dueDate != null) ...[
                AppSpacing.vGapSm,
                Padding(
                  padding: const EdgeInsets.only(left: 36),
                  child: Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      if (task.dueDate != null)
                        _buildChip(
                          context,
                          icon: Iconsax.calendar,
                          label: _formatDueDate(task.dueDate!),
                          color: task.isOverdue ? AppColors.error : null,
                        ),
                      _buildEffortChip(context, task.effort),
                      ...task.tags.take(2).map(
                            (tag) => _buildChip(context, label: tag),
                          ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        )
            .animate(delay: (index * 30).ms)
            .fadeIn(duration: 200.ms)
            .slideX(begin: 0.05, end: 0),
      ),
    );
  }

  Widget _buildDismissBackground(
    bool isDark,
    Color color,
    IconData icon,
    Alignment alignment,
  ) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: AppSpacing.borderRadiusLg,
      ),
      child: Icon(icon, color: color),
    );
  }

  Widget _buildPriorityIndicator(TaskPriority priority) {
    Color color;
    switch (priority) {
      case TaskPriority.low:
        color = AppColors.info;
        break;
      case TaskPriority.medium:
        color = AppColors.success;
        break;
      case TaskPriority.high:
        color = AppColors.warning;
        break;
      case TaskPriority.urgent:
        color = AppColors.error;
        break;
    }

    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildChip(
    BuildContext context, {
    IconData? icon,
    required String label,
    Color? color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final chipColor = color ??
        (isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: chipColor.withOpacity(0.1),
        borderRadius: AppSpacing.borderRadiusFull,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: chipColor),
            AppSpacing.hGapXs,
          ],
          Text(
            label,
            style: AppTypography.caption(color: chipColor),
          ),
        ],
      ),
    );
  }

  Widget _buildEffortChip(BuildContext context, TaskEffort effort) {
    final label = switch (effort) {
      TaskEffort.small => 'S',
      TaskEffort.medium => 'M',
      TaskEffort.large => 'L',
    };

    return _buildChip(context, label: label);
  }

  String _formatDueDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(date.year, date.month, date.day);

    if (dueDay == today) return 'Today';
    if (dueDay == today.add(const Duration(days: 1))) return 'Tomorrow';
    if (dueDay.isBefore(today)) return 'Overdue';

    final diff = dueDay.difference(today).inDays;
    if (diff < 7) return '${diff}d';

    return '${date.month}/${date.day}';
  }

  void _showTaskDetail(BuildContext context, WidgetRef ref) {
    AppBottomSheet.show(
      context: context,
      title: task.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (task.description != null && task.description!.isNotEmpty) ...[
            Text(
              task.description!,
              style: AppTypography.bodyMedium(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
            AppSpacing.vGapLg,
          ],
          _DetailRow(
            label: 'Lane',
            value: task.lane.name.toUpperCase(),
          ),
          _DetailRow(
            label: 'Priority',
            value: task.priority.name.toUpperCase(),
          ),
          _DetailRow(
            label: 'Effort',
            value: '${task.effortMinutes} min',
          ),
          if (task.dueDate != null)
            _DetailRow(
              label: 'Due',
              value: _formatDueDate(task.dueDate!),
            ),
        ],
      ),
      actions: [
        AppButton(
          label: task.isCompleted ? 'Uncomplete' : 'Complete',
          variant: AppButtonVariant.primary,
          onPressed: () {
            if (task.isCompleted) {
              ref.read(tasksRepositoryProvider).uncompleteTask(task.id);
            } else {
              ref.read(tasksRepositoryProvider).completeTask(task.id);
            }
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.bodyMedium(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
          Text(
            value,
            style: AppTypography.labelMedium(
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
