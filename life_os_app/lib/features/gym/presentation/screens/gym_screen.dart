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

class GymScreen extends ConsumerWidget {
  const GymScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final templatesAsync = ref.watch(workoutTemplatesProvider);
    final sessionsAsync = ref.watch(workoutSessionsProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
            title: Text(
              'Gym',
              style: AppTypography.h4(
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
            actions: [
              AppIconButton(
                icon: Iconsax.add_circle,
                onPressed: () => context.push('/gym/template/create'),
              ),
              AppSpacing.hGapSm,
            ],
          ),

          // Stats Card
          SliverToBoxAdapter(
            child: Padding(
              padding: AppSpacing.screenPadding,
              child: FutureBuilder<GymStats>(
                future: ref.read(gymRepositoryProvider).getGymStats(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const CardSkeleton();
                  }

                  final stats = snapshot.data!;
                  return _GymStatsCard(stats: stats)
                      .animate()
                      .fadeIn(duration: 300.ms)
                      .slideY(begin: 0.1, end: 0);
                },
              ),
            ),
          ),

          // Quick Start
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppSpacing.vGapLg,
                  Text(
                    'Quick Start',
                    style: AppTypography.h6(
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    ),
                  ),
                  AppSpacing.vGapMd,
                  GestureDetector(
                    onTap: () async {
                      HapticFeedback.mediumImpact();
                      final sessionId = await ref.read(gymRepositoryProvider).startSession(null);
                      if (context.mounted) {
                        context.push('/gym/session/$sessionId');
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        gradient: AppColors.accentGradient,
                        borderRadius: AppSpacing.borderRadiusLg,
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
                                  'Start Empty Workout',
                                  style: AppTypography.h6(color: Colors.white),
                                ),
                                Text(
                                  'Log exercises as you go',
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
                  )
                      .animate(delay: 100.ms)
                      .fadeIn(duration: 300.ms)
                      .slideY(begin: 0.1, end: 0),
                ],
              ),
            ),
          ),

          // Templates
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Templates',
                    style: AppTypography.h6(
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.push('/gym/template/create'),
                    child: Text(
                      'Create',
                      style: AppTypography.labelMedium(color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
          ),

          templatesAsync.when(
            data: (templates) {
              if (templates.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: AppSpacing.screenPadding,
                    child: AppCard(
                      child: Column(
                        children: [
                          Icon(
                            Iconsax.document,
                            size: 48,
                            color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                          ),
                          AppSpacing.vGapMd,
                          Text(
                            'No templates yet',
                            style: AppTypography.bodyMedium(
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final template = templates[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: _TemplateCard(
                          template: template,
                          onStart: () async {
                            HapticFeedback.mediumImpact();
                            final sessionId = await ref
                                .read(gymRepositoryProvider)
                                .startSession(template);
                            if (context.mounted) {
                              context.push('/gym/session/$sessionId');
                            }
                          },
                        )
                            .animate(delay: (index * 50).ms)
                            .fadeIn(duration: 200.ms)
                            .slideX(begin: 0.05, end: 0),
                      );
                    },
                    childCount: templates.length,
                  ),
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(
              child: Center(child: CustomLoader()),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: Center(child: Text('Error: $e')),
            ),
          ),

          // Recent Sessions
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                'Recent Sessions',
                style: AppTypography.h6(
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ),
              ),
            ),
          ),

          sessionsAsync.when(
            data: (sessions) {
              final completedSessions = sessions.where((s) => s.isCompleted).take(5).toList();

              if (completedSessions.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: AppSpacing.screenPadding,
                    child: Text(
                      'No sessions logged yet',
                      style: AppTypography.bodyMedium(
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.bottomNavHeight + AppSpacing.lg,
                ),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final session = completedSessions[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: _SessionCard(session: session),
                      );
                    },
                    childCount: completedSessions.length,
                  ),
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
            error: (e, _) => SliverToBoxAdapter(child: Text('Error: $e')),
          ),
        ],
      ),
    );
  }
}

class _GymStatsCard extends StatelessWidget {
  final GymStats stats;

  const _GymStatsCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  label: 'This Week',
                  value: '${stats.sessionsThisWeek}',
                  subtitle: 'sessions',
                ),
              ),
              Expanded(
                child: _StatItem(
                  label: 'Streak',
                  value: '${stats.currentStreak}',
                  subtitle: 'days',
                ),
              ),
              Expanded(
                child: _StatItem(
                  label: 'Volume',
                  value: '${(stats.weeklyVolume / 1000).toStringAsFixed(1)}k',
                  subtitle: 'lbs',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final String subtitle;

  const _StatItem({
    required this.label,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Text(
          label,
          style: AppTypography.labelSmall(
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          ),
        ),
        AppSpacing.vGapXs,
        Text(
          value,
          style: AppTypography.h3(
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          ),
        ),
        Text(
          subtitle,
          style: AppTypography.caption(
            color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
          ),
        ),
      ],
    );
  }
}

class _TemplateCard extends StatelessWidget {
  final WorkoutTemplate template;
  final VoidCallback onStart;

  const _TemplateCard({
    required this.template,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      onTap: onStart,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: AppSpacing.borderRadiusMd,
            ),
            child: Icon(
              Iconsax.weight,
              color: AppColors.primary,
            ),
          ),
          AppSpacing.hGapMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  template.name,
                  style: AppTypography.h6(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                ),
                Text(
                  '${template.exercises.length} exercises · ~${template.estimatedMinutes}min',
                  style: AppTypography.bodySmall(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Iconsax.play,
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  final WorkoutSession session;

  const _SessionCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: AppSpacing.borderRadiusMd,
            ),
            child: Icon(
              Iconsax.tick_circle,
              color: AppColors.success,
            ),
          ),
          AppSpacing.hGapMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.name,
                  style: AppTypography.bodyLarge(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                ),
                Text(
                  '${session.durationMinutes}min · ${session.totalSets} sets',
                  style: AppTypography.bodySmall(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
