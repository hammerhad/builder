import 'package:fl_chart/fl_chart.dart';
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

class HabitDetailScreen extends ConsumerStatefulWidget {
  final String habitId;

  const HabitDetailScreen({
    super.key,
    required this.habitId,
  });

  @override
  ConsumerState<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends ConsumerState<HabitDetailScreen> {
  HabitModel? _habit;
  HabitStats? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final habit = await ref.read(habitsRepositoryProvider).getHabit(widget.habitId);
    final stats = await ref.read(habitsRepositoryProvider).getHabitStats(widget.habitId);

    if (mounted) {
      setState(() {
        _habit = habit;
        _stats = stats;
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteHabit() async {
    final confirmed = await AppDialog.show(
      context: context,
      title: 'Delete Habit?',
      message: 'This will permanently delete "${_habit?.name}" and all its data.',
      confirmLabel: 'Delete',
      isDanger: true,
    );

    if (confirmed == true) {
      await ref.read(habitsRepositoryProvider).deleteHabit(widget.habitId);
      if (mounted) {
        context.pop();
        AppToast.success(context, 'Habit deleted');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        body: const Center(child: CustomLoader()),
      );
    }

    if (_habit == null) {
      return Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        body: EmptyStateCard(
          icon: Iconsax.warning_2,
          title: 'Habit not found',
          message: 'This habit may have been deleted',
          actionLabel: 'Go Back',
          onActionTap: () => context.pop(),
        ),
      );
    }

    final habitColor = Color(int.parse(_habit!.color.replaceFirst('#', '0xFF')));

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: habitColor,
            leading: AppIconButton(
              icon: Icons.arrow_back_rounded,
              color: Colors.white,
              backgroundColor: Colors.white.withOpacity(0.2),
              onPressed: () => context.pop(),
            ),
            actions: [
              AppIconButton(
                icon: Iconsax.edit,
                color: Colors.white,
                backgroundColor: Colors.white.withOpacity(0.2),
                onPressed: () {
                  // TODO: Edit habit
                },
              ),
              AppSpacing.hGapSm,
              AppIconButton(
                icon: Iconsax.trash,
                color: Colors.white,
                backgroundColor: Colors.white.withOpacity(0.2),
                onPressed: _deleteHabit,
              ),
              AppSpacing.hGapMd,
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      habitColor,
                      habitColor.withOpacity(0.8),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _habit!.name,
                          style: AppTypography.h2(color: Colors.white),
                        ),
                        if (_habit!.description != null) ...[
                          AppSpacing.vGapXs,
                          Text(
                            _habit!.description!,
                            style: AppTypography.bodyMedium(
                              color: Colors.white.withOpacity(0.8),
                            ),
                          ),
                        ],
                        AppSpacing.vGapMd,
                        Row(
                          children: [
                            StreakBadge(
                              streak: _habit!.currentStreak,
                              showFire: true,
                            ),
                            AppSpacing.hGapMd,
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: AppSpacing.borderRadiusFull,
                              ),
                              child: Text(
                                '${(_stats?.completionRate ?? 0 * 100).toInt()}% completion',
                                style: AppTypography.labelMedium(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Content
          SliverPadding(
            padding: AppSpacing.screenPadding,
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                AppSpacing.vGapLg,

                // Stats Cards
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'Best Streak',
                        value: '${_habit!.bestStreak}',
                        icon: Iconsax.cup,
                        color: AppColors.warning,
                      ),
                    ),
                    AppSpacing.hGapMd,
                    Expanded(
                      child: _StatCard(
                        label: 'Total Done',
                        value: '${_stats?.totalCompletions ?? 0}',
                        icon: Iconsax.tick_circle,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                )
                    .animate()
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: 0.1, end: 0),

                AppSpacing.vGapLg,

                // Completion Chart
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Monthly Trend',
                        style: AppTypography.h6(
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                        ),
                      ),
                      AppSpacing.vGapLg,
                      SizedBox(
                        height: 200,
                        child: _buildChart(isDark, habitColor),
                      ),
                    ],
                  ),
                )
                    .animate(delay: 100.ms)
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: 0.1, end: 0),

                AppSpacing.vGapLg,

                // Best Days
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Best Days',
                        style: AppTypography.h6(
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                        ),
                      ),
                      AppSpacing.vGapMd,
                      _buildWeekdayChart(isDark, habitColor),
                    ],
                  ),
                )
                    .animate(delay: 200.ms)
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: 0.1, end: 0),

                AppSpacing.vGapLg,

                // Settings
                AppCard(
                  child: Column(
                    children: [
                      _SettingRow(
                        label: 'Schedule',
                        value: _getScheduleText(),
                        icon: Iconsax.calendar,
                      ),
                      Divider(
                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      ),
                      _SettingRow(
                        label: 'Goal Type',
                        value: _habit!.goalType.name.toUpperCase(),
                        icon: Iconsax.flag,
                      ),
                      if (_habit!.reminderEnabled) ...[
                        Divider(
                          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                        ),
                        _SettingRow(
                          label: 'Reminder',
                          value: _habit!.reminderTime ?? 'Not set',
                          icon: Iconsax.notification,
                        ),
                      ],
                      Divider(
                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      ),
                      _SettingRow(
                        label: 'Streak Freezes',
                        value: '${_habit!.streakFreezes}',
                        icon: Iconsax.shield_tick,
                      ),
                    ],
                  ),
                )
                    .animate(delay: 300.ms)
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: 0.1, end: 0),

                SizedBox(height: AppSpacing.bottomNavHeight + AppSpacing.lg),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(bool isDark, Color habitColor) {
    final monthlyStats = _stats?.monthlyStats ?? [];

    if (monthlyStats.isEmpty) {
      return Center(
        child: Text(
          'Not enough data yet',
          style: AppTypography.bodyMedium(
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
          ),
        ),
      );
    }

    final spots = monthlyStats.reversed.toList().asMap().entries.map((entry) {
      return FlSpot(
        entry.key.toDouble(),
        entry.value.completions.toDouble(),
      );
    }).toList();

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 5,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: isDark
                  ? AppColors.darkBorder.withOpacity(0.5)
                  : AppColors.lightBorder.withOpacity(0.5),
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= monthlyStats.length) {
                  return const SizedBox.shrink();
                }
                final month = monthlyStats.reversed.toList()[index].month;
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    month.substring(5),
                    style: AppTypography.caption(
                      color: isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.lightTextTertiary,
                    ),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: AppTypography.caption(
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.lightTextTertiary,
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: habitColor,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: habitColor.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekdayChart(bool isDark, Color habitColor) {
    final weekdayCompletions = _stats?.weekdayCompletions ?? {};
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final maxValue = weekdayCompletions.values.isEmpty
        ? 1
        : weekdayCompletions.values.reduce((a, b) => a > b ? a : b);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(7, (index) {
        final dayNum = (index + 1).toString();
        final count = weekdayCompletions[dayNum] ?? 0;
        final height = maxValue > 0 ? (count / maxValue) * 60 : 0.0;

        return Column(
          children: [
            Container(
              width: 24,
              height: 60,
              alignment: Alignment.bottomCenter,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                width: 24,
                height: height,
                decoration: BoxDecoration(
                  color: habitColor.withOpacity(0.2 + (height / 60) * 0.8),
                  borderRadius: AppSpacing.borderRadiusSm,
                ),
              ),
            ),
            AppSpacing.vGapXs,
            Text(
              days[index],
              style: AppTypography.caption(
                color: isDark
                    ? AppColors.darkTextTertiary
                    : AppColors.lightTextTertiary,
              ),
            ),
          ],
        );
      }),
    );
  }

  String _getScheduleText() {
    switch (_habit!.scheduleType) {
      case HabitScheduleType.daily:
        return 'Every day';
      case HabitScheduleType.weekdays:
        return 'Weekdays only';
      case HabitScheduleType.weekends:
        return 'Weekends only';
      case HabitScheduleType.custom:
        final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        final selectedDays = _habit!.scheduleDays
            .map((d) => days[d - 1])
            .join(', ');
        return selectedDays;
    }
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: AppSpacing.borderRadiusSm,
            ),
            child: Icon(icon, color: color, size: AppSpacing.iconMd),
          ),
          AppSpacing.vGapMd,
          Text(
            value,
            style: AppTypography.h3(
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
          ),
          Text(
            label,
            style: AppTypography.labelSmall(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _SettingRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(
            icon,
            size: AppSpacing.iconMd,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
          ),
          AppSpacing.hGapMd,
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodyMedium(
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
          ),
          Text(
            value,
            style: AppTypography.labelMedium(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
