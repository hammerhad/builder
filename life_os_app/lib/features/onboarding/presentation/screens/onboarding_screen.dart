import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../shared/data/repositories/repositories.dart';

/// Onboarding state
final onboardingStepProvider = StateProvider<int>((ref) => 0);
final selectedGoalsProvider = StateProvider<List<String>>((ref) => []);
final northStarProvider = StateProvider<String>((ref) => '');
final weeklyTargetProvider = StateProvider<int>((ref) => 5);

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  final _northStarController = TextEditingController();
  bool _isLoading = false;

  final List<_GoalOption> _goalOptions = [
    _GoalOption(
      id: 'gym',
      label: 'Fitness',
      description: 'Build strength & consistency',
      icon: Iconsax.weight,
      color: AppColors.habitColors[0],
    ),
    _GoalOption(
      id: 'business',
      label: 'Business',
      description: 'Grow revenue & execution',
      icon: Iconsax.chart_2,
      color: AppColors.habitColors[1],
    ),
    _GoalOption(
      id: 'mind',
      label: 'Mind',
      description: 'Mental clarity & learning',
      icon: Iconsax.brain,
      color: AppColors.habitColors[2],
    ),
    _GoalOption(
      id: 'social',
      label: 'Social',
      description: 'Relationships & networking',
      icon: Iconsax.people,
      color: AppColors.habitColors[3],
    ),
    _GoalOption(
      id: 'discipline',
      label: 'Discipline',
      description: 'Habits & routines',
      icon: Iconsax.timer_1,
      color: AppColors.habitColors[4],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _northStarController.dispose();
    super.dispose();
  }

  void _nextStep() {
    HapticFeedback.lightImpact();
    final currentStep = ref.read(onboardingStepProvider);
    if (currentStep < 2) {
      ref.read(onboardingStepProvider.notifier).state = currentStep + 1;
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _previousStep() {
    HapticFeedback.lightImpact();
    final currentStep = ref.read(onboardingStepProvider);
    if (currentStep > 0) {
      ref.read(onboardingStepProvider.notifier).state = currentStep - 1;
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _completeOnboarding() async {
    setState(() => _isLoading = true);

    try {
      await ref.read(authRepositoryProvider).completeOnboarding(
            goals: ref.read(selectedGoalsProvider),
            northStar: ref.read(northStarProvider).isNotEmpty
                ? ref.read(northStarProvider)
                : null,
            weeklyTargetHours: ref.read(weeklyTargetProvider),
          );

      if (mounted) {
        context.go('/dashboard');
      }
    } catch (e) {
      if (mounted) {
        AppToast.error(context, 'Something went wrong. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentStep = ref.watch(onboardingStepProvider);
    final selectedGoals = ref.watch(selectedGoalsProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  if (currentStep > 0)
                    GestureDetector(
                      onTap: _previousStep,
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurfaceElevated
                              : AppColors.lightSurfaceElevated,
                          borderRadius: AppSpacing.borderRadiusSm,
                        ),
                        child: Icon(
                          Icons.arrow_back_rounded,
                          size: AppSpacing.iconMd,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 36),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (index) {
                        final isActive = index == currentStep;
                        final isCompleted = index < currentStep;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: isActive ? 32 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: isActive || isCompleted
                                ? AppColors.primary
                                : (isDark
                                    ? AppColors.darkSurfaceElevated
                                    : AppColors.lightSurfaceElevated),
                            borderRadius: AppSpacing.borderRadiusFull,
                          ),
                        );
                      }),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      _completeOnboarding();
                    },
                    child: Text(
                      'Skip',
                      style: AppTypography.buttonMedium(
                        color: isDark
                            ? AppColors.darkTextTertiary
                            : AppColors.lightTextTertiary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  // Step 1: Choose goals
                  _GoalsStep(
                    goalOptions: _goalOptions,
                    selectedGoals: selectedGoals,
                    onToggle: (goalId) {
                      HapticFeedback.lightImpact();
                      final goals = List<String>.from(selectedGoals);
                      if (goals.contains(goalId)) {
                        goals.remove(goalId);
                      } else {
                        goals.add(goalId);
                      }
                      ref.read(selectedGoalsProvider.notifier).state = goals;
                    },
                    isDark: isDark,
                  ),

                  // Step 2: North Star
                  _NorthStarStep(
                    controller: _northStarController,
                    onChanged: (value) {
                      ref.read(northStarProvider.notifier).state = value;
                    },
                    isDark: isDark,
                  ),

                  // Step 3: Weekly target
                  _WeeklyTargetStep(
                    value: ref.watch(weeklyTargetProvider),
                    onChanged: (value) {
                      ref.read(weeklyTargetProvider.notifier).state = value;
                    },
                    isDark: isDark,
                  ),
                ],
              ),
            ),

            // Bottom button
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.lg + MediaQuery.of(context).padding.bottom,
              ),
              child: AppButton(
                label: currentStep == 2 ? 'Get Started' : 'Continue',
                onPressed: currentStep == 0 && selectedGoals.isEmpty
                    ? null
                    : (_isLoading ? null : _nextStep),
                isLoading: _isLoading,
                trailingIcon: currentStep == 2 ? null : Icons.arrow_forward_rounded,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalOption {
  final String id;
  final String label;
  final String description;
  final IconData icon;
  final Color color;

  const _GoalOption({
    required this.id,
    required this.label,
    required this.description,
    required this.icon,
    required this.color,
  });
}

class _GoalsStep extends StatelessWidget {
  final List<_GoalOption> goalOptions;
  final List<String> selectedGoals;
  final Function(String) onToggle;
  final bool isDark;

  const _GoalsStep({
    required this.goalOptions,
    required this.selectedGoals,
    required this.onToggle,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: AppSpacing.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What do you want to\nimprove?',
            style: AppTypography.h2(
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
          )
              .animate()
              .fadeIn(duration: 300.ms)
              .slideX(begin: -0.1, end: 0),
          AppSpacing.vGapSm,
          Text(
            'Choose at least one area to focus on',
            style: AppTypography.bodyMedium(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          )
              .animate(delay: 100.ms)
              .fadeIn(duration: 300.ms),
          AppSpacing.vGapXl,
          ...goalOptions.asMap().entries.map((entry) {
            final index = entry.key;
            final option = entry.value;
            final isSelected = selectedGoals.contains(option.id);

            return GestureDetector(
              onTap: () => onToggle(option.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: isSelected
                      ? option.color.withOpacity(0.1)
                      : (isDark
                          ? AppColors.darkSurface
                          : AppColors.lightSurface),
                  borderRadius: AppSpacing.borderRadiusLg,
                  border: Border.all(
                    color: isSelected
                        ? option.color
                        : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: option.color.withOpacity(0.2),
                        borderRadius: AppSpacing.borderRadiusMd,
                      ),
                      child: Icon(
                        option.icon,
                        color: option.color,
                        size: AppSpacing.iconLg,
                      ),
                    ),
                    AppSpacing.hGapMd,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            option.label,
                            style: AppTypography.h6(
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                            ),
                          ),
                          Text(
                            option.description,
                            style: AppTypography.bodySmall(
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: isSelected ? option.color : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isSelected
                              ? option.color
                              : (isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder),
                          width: 2,
                        ),
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            )
                .animate(delay: (100 + index * 50).ms)
                .fadeIn(duration: 300.ms)
                .slideX(begin: 0.1, end: 0);
          }),
        ],
      ),
    );
  }
}

class _NorthStarStep extends StatelessWidget {
  final TextEditingController controller;
  final Function(String) onChanged;
  final bool isDark;

  const _NorthStarStep({
    required this.controller,
    required this.onChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: AppSpacing.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What\'s your North Star?',
            style: AppTypography.h2(
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
          )
              .animate()
              .fadeIn(duration: 300.ms)
              .slideX(begin: -0.1, end: 0),
          AppSpacing.vGapSm,
          Text(
            'Write one sentence that captures your ultimate goal. This is optional but powerful.',
            style: AppTypography.bodyMedium(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          )
              .animate(delay: 100.ms)
              .fadeIn(duration: 300.ms),
          AppSpacing.vGapXl,
          AppTextField(
            hint: 'e.g., "Build a $1M business while staying healthy and present for my family"',
            controller: controller,
            onChanged: onChanged,
            maxLines: 3,
          )
              .animate(delay: 200.ms)
              .fadeIn(duration: 300.ms),
          AppSpacing.vGapXl,
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: AppSpacing.borderRadiusLg,
              border: Border.all(
                color: AppColors.primary.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Iconsax.lamp_charge,
                  color: AppColors.primary,
                  size: AppSpacing.iconLg,
                ),
                AppSpacing.hGapMd,
                Expanded(
                  child: Text(
                    'Your North Star will appear on your dashboard to keep you motivated.',
                    style: AppTypography.bodySmall(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ),
              ],
            ),
          )
              .animate(delay: 300.ms)
              .fadeIn(duration: 300.ms),
        ],
      ),
    );
  }
}

class _WeeklyTargetStep extends StatelessWidget {
  final int value;
  final Function(int) onChanged;
  final bool isDark;

  const _WeeklyTargetStep({
    required this.value,
    required this.onChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: AppSpacing.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weekly commitment',
            style: AppTypography.h2(
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
          )
              .animate()
              .fadeIn(duration: 300.ms)
              .slideX(begin: -0.1, end: 0),
          AppSpacing.vGapSm,
          Text(
            'How many hours per week can you dedicate to your goals?',
            style: AppTypography.bodyMedium(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          )
              .animate(delay: 100.ms)
              .fadeIn(duration: 300.ms),
          AppSpacing.vGapXxxl,
          Center(
            child: Column(
              children: [
                Text(
                  '$value',
                  style: AppTypography.streak(
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  'hours per week',
                  style: AppTypography.bodyLarge(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          )
              .animate(delay: 200.ms)
              .fadeIn(duration: 300.ms)
              .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1)),
          AppSpacing.vGapXl,
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 8,
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: isDark
                  ? AppColors.darkSurfaceElevated
                  : AppColors.lightSurfaceElevated,
              thumbColor: Colors.white,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14),
              overlayColor: AppColors.primary.withOpacity(0.2),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
            ),
            child: Slider(
              value: value.toDouble(),
              min: 1,
              max: 20,
              divisions: 19,
              onChanged: (v) {
                HapticFeedback.selectionClick();
                onChanged(v.round());
              },
            ),
          )
              .animate(delay: 300.ms)
              .fadeIn(duration: 300.ms),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '1h',
                style: AppTypography.labelSmall(
                  color: isDark
                      ? AppColors.darkTextTertiary
                      : AppColors.lightTextTertiary,
                ),
              ),
              Text(
                '20h',
                style: AppTypography.labelSmall(
                  color: isDark
                      ? AppColors.darkTextTertiary
                      : AppColors.lightTextTertiary,
                ),
              ),
            ],
          ),
          AppSpacing.vGapXl,
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceElevated
                  : AppColors.lightSurfaceElevated,
              borderRadius: AppSpacing.borderRadiusLg,
            ),
            child: Row(
              children: [
                Icon(
                  _getRecommendationIcon(value),
                  color: _getRecommendationColor(value),
                  size: AppSpacing.iconLg,
                ),
                AppSpacing.hGapMd,
                Expanded(
                  child: Text(
                    _getRecommendation(value),
                    style: AppTypography.bodySmall(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ),
              ],
            ),
          )
              .animate(delay: 400.ms)
              .fadeIn(duration: 300.ms),
        ],
      ),
    );
  }

  IconData _getRecommendationIcon(int hours) {
    if (hours <= 3) return Iconsax.timer_start;
    if (hours <= 7) return Iconsax.timer_1;
    if (hours <= 12) return Iconsax.flash_1;
    return Iconsax.cup;
  }

  Color _getRecommendationColor(int hours) {
    if (hours <= 3) return AppColors.info;
    if (hours <= 7) return AppColors.success;
    if (hours <= 12) return AppColors.warning;
    return AppColors.error;
  }

  String _getRecommendation(int hours) {
    if (hours <= 3) {
      return 'Great start! Perfect for building small, consistent habits.';
    }
    if (hours <= 7) {
      return 'Solid commitment. This is enough to see real progress.';
    }
    if (hours <= 12) {
      return 'Ambitious! Make sure to schedule recovery time too.';
    }
    return 'Intense schedule. Consider if this is sustainable long-term.';
  }
}
