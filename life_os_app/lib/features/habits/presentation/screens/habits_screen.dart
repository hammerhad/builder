import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../shared/data/repositories/repositories.dart';
import '../../../../shared/domain/models/models.dart';

/// Selected month provider
final selectedMonthProvider = StateProvider<DateTime>((ref) => DateTime.now());

class HabitsScreen extends ConsumerStatefulWidget {
  const HabitsScreen({super.key});

  @override
  ConsumerState<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends ConsumerState<HabitsScreen> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _previousMonth() {
    HapticFeedback.lightImpact();
    final current = ref.read(selectedMonthProvider);
    ref.read(selectedMonthProvider.notifier).state = DateTime(
      current.year,
      current.month - 1,
    );
  }

  void _nextMonth() {
    HapticFeedback.lightImpact();
    final current = ref.read(selectedMonthProvider);
    final now = DateTime.now();
    final next = DateTime(current.year, current.month + 1);

    // Don't allow going past current month
    if (next.isBefore(DateTime(now.year, now.month + 1))) {
      ref.read(selectedMonthProvider.notifier).state = next;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedMonth = ref.watch(selectedMonthProvider);
    final habitsAsync = ref.watch(habitsStreamProvider);
    final monthStr = DateFormat('yyyy-MM').format(selectedMonth);
    final logsAsync = ref.watch(habitLogsForMonthProvider(monthStr));
    final now = DateTime.now();
    final isCurrentMonth = selectedMonth.year == now.year && selectedMonth.month == now.month;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 100,
            floating: true,
            pinned: true,
            backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
            title: Text(
              'Habits',
              style: AppTypography.h4(
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
            actions: [
              AppIconButton(
                icon: Iconsax.add_circle,
                onPressed: () => context.push('/habits/create'),
              ),
              AppSpacing.hGapSm,
            ],
          ),

          // Month Selector
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: _previousMonth,
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceElevated
                            : AppColors.lightSurfaceElevated,
                        borderRadius: AppSpacing.borderRadiusSm,
                      ),
                      child: Icon(
                        Icons.chevron_left_rounded,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      // Reset to current month
                      if (!isCurrentMonth) {
                        HapticFeedback.lightImpact();
                        ref.read(selectedMonthProvider.notifier).state = now;
                      }
                    },
                    child: Column(
                      children: [
                        Text(
                          DateFormat('MMMM yyyy').format(selectedMonth),
                          style: AppTypography.h5(
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                        if (!isCurrentMonth)
                          Text(
                            'Tap to go to today',
                            style: AppTypography.caption(
                              color: AppColors.primary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: isCurrentMonth ? null : _nextMonth,
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceElevated
                            : AppColors.lightSurfaceElevated,
                        borderRadius: AppSpacing.borderRadiusSm,
                      ),
                      child: Icon(
                        Icons.chevron_right_rounded,
                        color: isCurrentMonth
                            ? (isDark
                                ? AppColors.darkTextDisabled
                                : AppColors.lightTextDisabled)
                            : (isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary),
                      ),
                    ),
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(duration: 200.ms),
          ),

          // Habits Grid
          habitsAsync.when(
            data: (habits) {
              if (habits.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyStateCard(
                    icon: Iconsax.tick_square,
                    title: 'No habits yet',
                    message: 'Create your first habit to start tracking',
                    actionLabel: 'Create Habit',
                    onActionTap: () => context.push('/habits/create'),
                  ),
                );
              }

              return logsAsync.when(
                data: (logs) {
                  return SliverToBoxAdapter(
                    child: _HabitGrid(
                      habits: habits,
                      logs: logs,
                      selectedMonth: selectedMonth,
                      isDark: isDark,
                      onToggle: (habitId, date) => _toggleHabit(habitId, date),
                      onHabitTap: (habitId) => context.push('/habits/$habitId'),
                    ),
                  );
                },
                loading: () => const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.xxl),
                    child: HabitGridSkeleton(),
                  ),
                ),
                error: (e, _) => SliverToBoxAdapter(
                  child: Center(child: Text('Error: $e')),
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.xxl),
                child: HabitGridSkeleton(),
              ),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: Center(child: Text('Error: $e')),
            ),
          ),

          // Bottom padding
          SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.bottomNavHeight + AppSpacing.lg),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleHabit(String habitId, String date) async {
    HapticFeedback.lightImpact();
    await ref.read(habitsRepositoryProvider).toggleHabit(habitId, date);
  }
}

class _HabitGrid extends StatelessWidget {
  final List<HabitModel> habits;
  final Map<String, HabitLog> logs;
  final DateTime selectedMonth;
  final bool isDark;
  final Function(String habitId, String date) onToggle;
  final Function(String habitId) onHabitTap;

  const _HabitGrid({
    required this.habits,
    required this.logs,
    required this.selectedMonth,
    required this.isDark,
    required this.onToggle,
    required this.onHabitTap,
  });

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateTime(selectedMonth.year, selectedMonth.month + 1, 0).day;
    final today = DateTime.now();
    final todayStr = DateFormat('yyyy-MM-dd').format(today);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Day headers
          Row(
            children: [
              SizedBox(
                width: AppSpacing.habitNameWidth,
                child: Text(
                  '',
                  style: AppTypography.labelSmall(
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.lightTextTertiary,
                  ),
                ),
              ),
              AppSpacing.hGapSm,
              ...List.generate(daysInMonth, (index) {
                final day = index + 1;
                final date = DateTime(selectedMonth.year, selectedMonth.month, day);
                final isToday = DateFormat('yyyy-MM-dd').format(date) == todayStr;
                final isWeekend = date.weekday == 6 || date.weekday == 7;

                return Container(
                  width: AppSpacing.habitCellSize,
                  margin: const EdgeInsets.only(right: AppSpacing.habitCellSpacing),
                  child: Column(
                    children: [
                      Text(
                        DateFormat('E').format(date)[0],
                        style: AppTypography.caption(
                          color: isWeekend
                              ? AppColors.primary.withOpacity(0.7)
                              : (isDark
                                  ? AppColors.darkTextTertiary
                                  : AppColors.lightTextTertiary),
                        ),
                      ),
                      AppSpacing.vGapXs,
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isToday ? AppColors.primary : Colors.transparent,
                          borderRadius: AppSpacing.borderRadiusSm,
                        ),
                        child: Text(
                          '$day',
                          style: AppTypography.labelSmall(
                            color: isToday
                                ? Colors.white
                                : (isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
          AppSpacing.vGapMd,

          // Habit rows
          ...habits.asMap().entries.map((entry) {
            final index = entry.key;
            final habit = entry.value;
            final habitColor = Color(int.parse(habit.color.replaceFirst('#', '0xFF')));

            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                children: [
                  // Habit name
                  GestureDetector(
                    onTap: () => onHabitTap(habit.id),
                    onLongPress: () => onHabitTap(habit.id),
                    child: Container(
                      width: AppSpacing.habitNameWidth,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 4,
                            height: 24,
                            decoration: BoxDecoration(
                              color: habitColor,
                              borderRadius: AppSpacing.borderRadiusFull,
                            ),
                          ),
                          AppSpacing.hGapSm,
                          Expanded(
                            child: Text(
                              habit.name,
                              style: AppTypography.labelMedium(
                                color: isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.lightTextPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  AppSpacing.hGapSm,

                  // Day cells
                  ...List.generate(daysInMonth, (dayIndex) {
                    final day = dayIndex + 1;
                    final date = DateTime(selectedMonth.year, selectedMonth.month, day);
                    final dateStr = DateFormat('yyyy-MM-dd').format(date);
                    final logId = '${dateStr}_${habit.id}';
                    final log = logs[logId];
                    final isToday = dateStr == todayStr;
                    final isFuture = date.isAfter(today);
                    final isScheduled = habit.isScheduledForDay(date.weekday);

                    HabitCellState state;
                    if (isFuture) {
                      state = HabitCellState.future;
                    } else if (log?.completed == true) {
                      state = HabitCellState.completed;
                    } else if (!isScheduled) {
                      state = HabitCellState.empty;
                    } else if (date.isBefore(today) && log == null) {
                      state = HabitCellState.missed;
                    } else {
                      state = HabitCellState.empty;
                    }

                    return Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.habitCellSpacing),
                      child: HabitCell(
                        state: state,
                        color: habitColor,
                        value: log?.intensity,
                        isToday: isToday,
                        onTap: isFuture || !isScheduled
                            ? null
                            : () => onToggle(habit.id, dateStr),
                        onLongPress: () => onHabitTap(habit.id),
                      ),
                    );
                  }),
                ],
              )
                  .animate(delay: (index * 30).ms)
                  .fadeIn(duration: 200.ms)
                  .slideX(begin: 0.05, end: 0),
            );
          }),
        ],
      ),
    );
  }
}
