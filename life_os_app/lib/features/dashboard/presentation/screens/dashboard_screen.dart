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

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    _checkDailyCheckIn();
  }

  Future<void> _checkDailyCheckIn() async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    final hasCheckedIn = await ref.read(journalRepositoryProvider).hasCheckedInToday();
    if (!hasCheckedIn && mounted) {
      context.push('/mood-checkin');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 120,
            floating: true,
            pinned: true,
            backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
            flexibleSpace: FlexibleSpaceBar(
              background: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getGreeting(),
                              style: AppTypography.bodyMedium(
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary,
                              ),
                            ),
                            user.when(
                              data: (u) => Text(
                                u?.displayName ?? 'Champion',
                                style: AppTypography.h3(
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                              loading: () => SkeletonLoader(height: 28, width: 120),
                              error: (_, __) => Text(
                                'Champion',
                                style: AppTypography.h3(
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            AppIconButton(
                              icon: Iconsax.notification,
                              onPressed: () {
                                // TODO: Notifications
                              },
                            ),
                            AppSpacing.hGapSm,
                            GestureDetector(
                              onTap: () => context.push('/settings'),
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  borderRadius: AppSpacing.borderRadiusMd,
                                ),
                                child: user.when(
                                  data: (u) => u?.photoUrl != null
                                      ? ClipRRect(
                                          borderRadius: AppSpacing.borderRadiusMd,
                                          child: Image.network(
                                            u!.photoUrl!,
                                            fit: BoxFit.cover,
                                          ),
                                        )
                                      : Center(
                                          child: Text(
                                            (u?.displayName ?? 'U')[0].toUpperCase(),
                                            style: AppTypography.h5(color: Colors.white),
                                          ),
                                        ),
                                  loading: () => const SizedBox.shrink(),
                                  error: (_, __) => const Icon(
                                    Iconsax.user,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Content
          SliverPadding(
            padding: AppSpacing.screenPadding,
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Today's Progress
                _TodayProgressCard()
                    .animate()
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: 0.1, end: 0),
                AppSpacing.vGapLg,

                // North Star (if set)
                user.when(
                  data: (u) {
                    if (u?.northStar != null && u!.northStar!.isNotEmpty) {
                      return Column(
                        children: [
                          _NorthStarCard(northStar: u.northStar!)
                              .animate(delay: 100.ms)
                              .fadeIn(duration: 300.ms)
                              .slideY(begin: 0.1, end: 0),
                          AppSpacing.vGapLg,
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),

                // Weekly Overview
                _WeeklyOverviewCard()
                    .animate(delay: 200.ms)
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: 0.1, end: 0),
                AppSpacing.vGapLg,

                // Quick Actions
                _QuickActionsRow()
                    .animate(delay: 300.ms)
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: 0.1, end: 0),
                AppSpacing.vGapLg,

                // Focus Mode Button
                _FocusModeButton()
                    .animate(delay: 400.ms)
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: 0.1, end: 0),
                AppSpacing.vGapLg,

                // Momentum Score
                _MomentumCard()
                    .animate(delay: 500.ms)
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: 0.1, end: 0),

                // Bottom padding for nav bar
                SizedBox(height: AppSpacing.bottomNavHeight + AppSpacing.lg),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}

class _TodayProgressCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final habitsAsync = ref.watch(habitsStreamProvider);
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final month = DateFormat('yyyy-MM').format(DateTime.now());
    final logsAsync = ref.watch(habitLogsForMonthProvider(month));

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Today',
                style: AppTypography.h5(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              Text(
                DateFormat('EEEE, MMM d').format(DateTime.now()),
                style: AppTypography.bodySmall(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
            ],
          ),
          AppSpacing.vGapLg,
          habitsAsync.when(
            data: (habits) {
              final scheduledHabits = habits
                  .where((h) => h.isScheduledForDay(DateTime.now().weekday))
                  .toList();

              if (scheduledHabits.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Text(
                      'No habits scheduled for today',
                      style: AppTypography.bodyMedium(
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                  ),
                );
              }

              return logsAsync.when(
                data: (logs) {
                  int completed = 0;
                  for (final habit in scheduledHabits) {
                    final logId = '${today}_${habit.id}';
                    if (logs[logId]?.completed == true) {
                      completed++;
                    }
                  }

                  final progress = completed / scheduledHabits.length;

                  return Row(
                    children: [
                      ProgressRing(
                        progress: progress,
                        size: 80,
                        strokeWidth: 8,
                        showPercentage: true,
                      ),
                      AppSpacing.hGapLg,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$completed of ${scheduledHabits.length} habits',
                              style: AppTypography.h6(
                                color: isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.lightTextPrimary,
                              ),
                            ),
                            AppSpacing.vGapXs,
                            Text(
                              _getProgressMessage(progress),
                              style: AppTypography.bodySmall(
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
                loading: () => const Center(child: CustomLoader(size: 32)),
                error: (_, __) => const Text('Error loading logs'),
              );
            },
            loading: () => const Center(child: CustomLoader(size: 32)),
            error: (_, __) => const Text('Error loading habits'),
          ),
        ],
      ),
    );
  }

  String _getProgressMessage(double progress) {
    if (progress == 0) return 'Let\'s get started!';
    if (progress < 0.25) return 'You\'re building momentum';
    if (progress < 0.5) return 'Great progress!';
    if (progress < 0.75) return 'You\'re on fire!';
    if (progress < 1) return 'Almost there!';
    return 'Perfect day!';
  }
}

class _NorthStarCard extends StatelessWidget {
  final String northStar;

  const _NorthStarCard({required this.northStar});

  @override
  Widget build(BuildContext context) {
    return AccentCard(
      gradient: AppColors.primaryGradient,
      child: Row(
        children: [
          Icon(
            Iconsax.star,
            color: Colors.white.withOpacity(0.9),
            size: AppSpacing.iconLg,
          ),
          AppSpacing.hGapMd,
          Expanded(
            child: Text(
              northStar,
              style: AppTypography.bodyMedium(
                color: Colors.white.withOpacity(0.95),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyOverviewCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'This Week',
                style: AppTypography.h6(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              GestureDetector(
                onTap: () => context.push('/analytics'),
                child: Text(
                  'See all',
                  style: AppTypography.labelMedium(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.vGapLg,
          FutureBuilder<List<double>>(
            future: ref.read(habitsRepositoryProvider).getWeeklyCompletionRates(),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                final today = DateTime.now().weekday - 1;
                return WeeklyProgressRings(
                  dailyProgress: snapshot.data!,
                  highlightIndex: today,
                );
              }
              return const Center(child: CustomLoader(size: 32));
            },
          ),
        ],
      ),
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final actions = [
      _QuickAction(
        icon: Iconsax.add_circle,
        label: 'Habit',
        color: AppColors.habitColors[0],
        onTap: () => context.push('/habits/create'),
      ),
      _QuickAction(
        icon: Iconsax.task,
        label: 'Task',
        color: AppColors.habitColors[1],
        onTap: () => context.push('/tasks/create'),
      ),
      _QuickAction(
        icon: Iconsax.weight,
        label: 'Workout',
        color: AppColors.habitColors[2],
        onTap: () => context.push('/gym'),
      ),
      _QuickAction(
        icon: Iconsax.edit,
        label: 'Journal',
        color: AppColors.habitColors[3],
        onTap: () => context.push('/journal'),
      ),
    ];

    return Row(
      children: actions.map((action) {
        return Expanded(
          child: GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              action.onTap();
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurface
                    : AppColors.lightSurface,
                borderRadius: AppSpacing.borderRadiusMd,
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: action.color.withOpacity(0.1),
                      borderRadius: AppSpacing.borderRadiusSm,
                    ),
                    child: Icon(
                      action.icon,
                      color: action.color,
                      size: AppSpacing.iconMd,
                    ),
                  ),
                  AppSpacing.vGapSm,
                  Text(
                    action.label,
                    style: AppTypography.labelSmall(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
}

class _FocusModeButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        _showFocusMode(context, ref);
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          gradient: AppColors.accentGradient,
          borderRadius: AppSpacing.borderRadiusLg,
          boxShadow: AppShadows.accentGlow,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: AppSpacing.borderRadiusMd,
              ),
              child: const Icon(
                Iconsax.flash_1,
                color: Colors.white,
                size: AppSpacing.iconLg,
              ),
            ),
            AppSpacing.hGapMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Focus Mode',
                    style: AppTypography.h6(color: Colors.white),
                  ),
                  Text(
                    'See what to do next',
                    style: AppTypography.bodySmall(
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_rounded,
              color: Colors.white.withOpacity(0.8),
            ),
          ],
        ),
      ),
    );
  }

  void _showFocusMode(BuildContext context, WidgetRef ref) {
    AppBottomSheet.show(
      context: context,
      title: 'Focus Mode',
      child: FutureBuilder<List<TaskModel>>(
        future: ref.read(tasksRepositoryProvider).getSuggestedTasks(),
        builder: (context, snapshot) {
          final isDark = Theme.of(context).brightness == Brightness.dark;

          if (!snapshot.hasData) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.xxl),
                child: CustomLoader(),
              ),
            );
          }

          final tasks = snapshot.data!;

          if (tasks.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Column(
                children: [
                  Icon(
                    Iconsax.tick_circle,
                    size: 64,
                    color: AppColors.success,
                  ),
                  AppSpacing.vGapMd,
                  Text(
                    'All caught up!',
                    style: AppTypography.h5(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                  AppSpacing.vGapSm,
                  Text(
                    'No urgent tasks right now',
                    style: AppTypography.bodyMedium(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your next actions:',
                style: AppTypography.labelMedium(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
              AppSpacing.vGapMd,
              ...tasks.asMap().entries.map((entry) {
                final index = entry.key;
                final task = entry.value;
                final labels = ['NOW', 'NEXT', 'LATER'];

                return Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceElevated
                        : AppColors.lightSurfaceElevated,
                    borderRadius: AppSpacing.borderRadiusMd,
                    border: index == 0
                        ? Border.all(color: AppColors.primary, width: 2)
                        : null,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: index == 0
                              ? AppColors.primary
                              : (isDark
                                  ? AppColors.darkSurfaceHighest
                                  : AppColors.lightSurfaceHighest),
                          borderRadius: AppSpacing.borderRadiusSm,
                        ),
                        child: Text(
                          labels[index],
                          style: AppTypography.captionBold(
                            color: index == 0
                                ? Colors.white
                                : (isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary),
                          ),
                        ),
                      ),
                      AppSpacing.hGapMd,
                      Expanded(
                        child: Text(
                          task.title,
                          style: AppTypography.bodyMedium(
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _MomentumCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Momentum',
                style: AppTypography.h6(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: AppSpacing.borderRadiusFull,
                ),
                child: Row(
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 12)),
                    AppSpacing.hGapXs,
                    Text(
                      '7 day streak',
                      style: AppTypography.labelSmall(
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.vGapLg,
          Row(
            children: [
              const MomentumIndicator(score: 75),
              AppSpacing.hGapXl,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _MomentumInsight(
                      emoji: '⚡',
                      text: 'You\'re 1 habit away from a perfect week',
                    ),
                    AppSpacing.vGapSm,
                    _MomentumInsight(
                      emoji: '🎯',
                      text: 'Best streak: 14 days',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MomentumInsight extends StatelessWidget {
  final String emoji;
  final String text;

  const _MomentumInsight({
    required this.emoji,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 14)),
        AppSpacing.hGapSm,
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodySmall(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
