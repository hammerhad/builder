import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/custom_loader.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../shared/domain/models/workout_model.dart';

final currentSessionProvider = StateProvider<WorkoutSession?>((ref) => null);
final sessionTimerProvider = StateProvider<Duration>((ref) => Duration.zero);
final currentExerciseIndexProvider = StateProvider<int>((ref) => 0);

class WorkoutSessionScreen extends ConsumerStatefulWidget {
  final String? templateId;

  const WorkoutSessionScreen({super.key, this.templateId});

  @override
  ConsumerState<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends ConsumerState<WorkoutSessionScreen>
    with TickerProviderStateMixin {
  late AnimationController _timerController;
  bool _isResting = false;
  int _restSeconds = 90;
  int _currentRestSeconds = 0;

  @override
  void initState() {
    super.initState();
    _timerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
    _initSession();
  }

  void _initSession() {
    // Initialize workout session
    final session = WorkoutSession(
      id: const Uuid().v4(),
      templateId: widget.templateId,
      templateName: widget.templateId != null ? 'Push Day A' : 'Quick Workout',
      startTime: DateTime.now(),
      exercises: [
        Exercise(
          id: const Uuid().v4(),
          name: 'Bench Press',
          muscleGroup: 'Chest',
          sets: [
            ExerciseSet(reps: 8, weight: 135, isCompleted: false),
            ExerciseSet(reps: 8, weight: 135, isCompleted: false),
            ExerciseSet(reps: 8, weight: 135, isCompleted: false),
            ExerciseSet(reps: 8, weight: 135, isCompleted: false),
          ],
        ),
        Exercise(
          id: const Uuid().v4(),
          name: 'Incline Dumbbell Press',
          muscleGroup: 'Chest',
          sets: [
            ExerciseSet(reps: 10, weight: 50, isCompleted: false),
            ExerciseSet(reps: 10, weight: 50, isCompleted: false),
            ExerciseSet(reps: 10, weight: 50, isCompleted: false),
          ],
        ),
        Exercise(
          id: const Uuid().v4(),
          name: 'Cable Flyes',
          muscleGroup: 'Chest',
          sets: [
            ExerciseSet(reps: 12, weight: 30, isCompleted: false),
            ExerciseSet(reps: 12, weight: 30, isCompleted: false),
            ExerciseSet(reps: 12, weight: 30, isCompleted: false),
          ],
        ),
        Exercise(
          id: const Uuid().v4(),
          name: 'Overhead Press',
          muscleGroup: 'Shoulders',
          sets: [
            ExerciseSet(reps: 8, weight: 95, isCompleted: false),
            ExerciseSet(reps: 8, weight: 95, isCompleted: false),
            ExerciseSet(reps: 8, weight: 95, isCompleted: false),
          ],
        ),
        Exercise(
          id: const Uuid().v4(),
          name: 'Tricep Pushdowns',
          muscleGroup: 'Triceps',
          sets: [
            ExerciseSet(reps: 12, weight: 50, isCompleted: false),
            ExerciseSet(reps: 12, weight: 50, isCompleted: false),
            ExerciseSet(reps: 12, weight: 50, isCompleted: false),
          ],
        ),
      ],
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(currentSessionProvider.notifier).state = session;
    });
  }

  @override
  void dispose() {
    _timerController.dispose();
    super.dispose();
  }

  void _startRestTimer() {
    setState(() {
      _isResting = true;
      _currentRestSeconds = _restSeconds;
    });
    HapticService.light();

    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted || !_isResting) return false;

      setState(() {
        _currentRestSeconds--;
      });

      if (_currentRestSeconds <= 0) {
        setState(() {
          _isResting = false;
        });
        HapticService.medium();
        return false;
      }
      return true;
    });
  }

  void _skipRest() {
    setState(() {
      _isResting = false;
      _currentRestSeconds = 0;
    });
    HapticService.light();
  }

  void _completeSet(int exerciseIndex, int setIndex) {
    final session = ref.read(currentSessionProvider);
    if (session == null) return;

    final exercises = List<Exercise>.from(session.exercises);
    final exercise = exercises[exerciseIndex];
    final sets = List<ExerciseSet>.from(exercise.sets);
    sets[setIndex] = sets[setIndex].copyWith(isCompleted: true);
    exercises[exerciseIndex] = exercise.copyWith(sets: sets);

    ref.read(currentSessionProvider.notifier).state = session.copyWith(
      exercises: exercises,
    );

    HapticService.success();
    _startRestTimer();
  }

  void _finishWorkout() {
    final session = ref.read(currentSessionProvider);
    if (session == null) return;

    final completedSession = session.copyWith(
      endTime: DateTime.now(),
      isCompleted: true,
    );

    // TODO: Save to repository
    HapticService.success();
    AppToast.success(context, 'Workout completed! Great job 💪');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(currentSessionProvider);
    final currentExerciseIndex = ref.watch(currentExerciseIndexProvider);

    if (session == null) {
      return const Scaffold(
        body: Center(child: CustomLoader()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.dark.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(session),
            if (_isResting) _buildRestTimer(),
            Expanded(
              child: _buildExerciseList(session, currentExerciseIndex),
            ),
            _buildBottomBar(session),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(WorkoutSession session) {
    final elapsed = DateTime.now().difference(session.startTime);
    final completedSets = session.exercises
        .expand((e) => e.sets)
        .where((s) => s.isCompleted)
        .length;
    final totalSets = session.exercises.expand((e) => e.sets).length;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.dark.surface,
        border: Border(
          bottom: BorderSide(
            color: AppColors.dark.border,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => _showExitConfirmation(),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.dark.surfaceLight,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Icon(
                    Iconsax.arrow_left,
                    color: AppColors.dark.textPrimary,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.templateName ?? 'Quick Workout',
                      style: AppTypography.headingSmall.copyWith(
                        color: AppColors.dark.textPrimary,
                      ),
                    ),
                    AnimatedBuilder(
                      animation: _timerController,
                      builder: (context, child) {
                        final now = DateTime.now();
                        final duration = now.difference(session.startTime);
                        return Text(
                          _formatDuration(duration),
                          style: AppTypography.mono.copyWith(
                            color: AppColors.brand.primary,
                            fontSize: 14,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.brand.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                ),
                child: Text(
                  '$completedSets / $totalSets sets',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.brand.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            child: LinearProgressIndicator(
              value: totalSets > 0 ? completedSets / totalSets : 0,
              backgroundColor: AppColors.dark.surfaceLight,
              valueColor: AlwaysStoppedAnimation(AppColors.brand.primary),
              minHeight: 6,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.1, end: 0);
  }

  Widget _buildRestTimer() {
    final progress = _currentRestSeconds / _restSeconds;

    return Container(
      margin: const EdgeInsets.all(AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.brand.primary.withOpacity(0.2),
            AppColors.brand.secondary.withOpacity(0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: AppColors.brand.primary.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Rest Timer',
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.dark.textSecondary,
                ),
              ),
              GestureDetector(
                onTap: _skipRest,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.dark.surfaceLight,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  ),
                  child: Text(
                    'Skip',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.dark.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 120,
                height: 120,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 8,
                  backgroundColor: AppColors.dark.surfaceLight,
                  valueColor: AlwaysStoppedAnimation(AppColors.brand.primary),
                ),
              ),
              Column(
                children: [
                  Text(
                    '$_currentRestSeconds',
                    style: AppTypography.displayLarge.copyWith(
                      color: AppColors.dark.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'seconds',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.dark.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          // Rest time adjustment
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _RestAdjustButton(
                icon: Iconsax.minus,
                onTap: () {
                  setState(() {
                    _currentRestSeconds = (_currentRestSeconds - 15).clamp(0, 300);
                  });
                },
              ),
              const SizedBox(width: AppSpacing.lg),
              _RestAdjustButton(
                icon: Iconsax.add,
                onTap: () {
                  setState(() {
                    _currentRestSeconds = (_currentRestSeconds + 15).clamp(0, 300);
                  });
                },
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9));
  }

  Widget _buildExerciseList(WorkoutSession session, int currentIndex) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: session.exercises.length,
      itemBuilder: (context, index) {
        final exercise = session.exercises[index];
        final isCurrentExercise = index == currentIndex;

        return _ExerciseCard(
          exercise: exercise,
          exerciseIndex: index,
          isExpanded: isCurrentExercise,
          onSetComplete: (setIndex) => _completeSet(index, setIndex),
          onTap: () {
            ref.read(currentExerciseIndexProvider.notifier).state = index;
          },
        ).animate(delay: Duration(milliseconds: index * 50))
          .fadeIn()
          .slideX(begin: 0.05, end: 0);
      },
    );
  }

  Widget _buildBottomBar(WorkoutSession session) {
    final allCompleted = session.exercises
        .expand((e) => e.sets)
        .every((s) => s.isCompleted);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.dark.surface,
        border: Border(
          top: BorderSide(color: AppColors.dark.border),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Add Exercise',
                icon: Iconsax.add,
                variant: AppButtonVariant.secondary,
                onPressed: () {
                  // TODO: Show exercise picker
                },
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: AppButton(
                label: allCompleted ? 'Finish' : 'End Early',
                icon: allCompleted ? Iconsax.tick_circle : Iconsax.stop,
                variant: allCompleted ? AppButtonVariant.primary : AppButtonVariant.secondary,
                onPressed: _finishWorkout,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showExitConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.dark.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        title: Text(
          'End Workout?',
          style: AppTypography.headingSmall.copyWith(
            color: AppColors.dark.textPrimary,
          ),
        ),
        content: Text(
          'Your progress will be saved, but this workout will be marked as incomplete.',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.dark.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Continue',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.dark.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.pop();
            },
            child: Text(
              'End Workout',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.semantic.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

class _ExerciseCard extends StatefulWidget {
  final Exercise exercise;
  final int exerciseIndex;
  final bool isExpanded;
  final Function(int) onSetComplete;
  final VoidCallback onTap;

  const _ExerciseCard({
    required this.exercise,
    required this.exerciseIndex,
    required this.isExpanded,
    required this.onSetComplete,
    required this.onTap,
  });

  @override
  State<_ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends State<_ExerciseCard> {
  @override
  Widget build(BuildContext context) {
    final completedSets = widget.exercise.sets.where((s) => s.isCompleted).length;
    final totalSets = widget.exercise.sets.length;
    final isComplete = completedSets == totalSets;

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        decoration: BoxDecoration(
          color: widget.isExpanded
              ? AppColors.dark.surfaceLight
              : AppColors.dark.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: isComplete
                ? AppColors.semantic.success.withOpacity(0.5)
                : widget.isExpanded
                    ? AppColors.brand.primary.withOpacity(0.3)
                    : AppColors.dark.border,
            width: widget.isExpanded ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isComplete
                          ? AppColors.semantic.success.withOpacity(0.1)
                          : AppColors.brand.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Icon(
                      isComplete ? Iconsax.tick_circle5 : Iconsax.weight,
                      color: isComplete
                          ? AppColors.semantic.success
                          : AppColors.brand.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.exercise.name,
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.dark.textPrimary,
                          ),
                        ),
                        Text(
                          widget.exercise.muscleGroup,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.dark.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.dark.background,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    ),
                    child: Text(
                      '$completedSets / $totalSets',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.dark.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Icon(
                    widget.isExpanded
                        ? Iconsax.arrow_up_2
                        : Iconsax.arrow_down_1,
                    color: AppColors.dark.textTertiary,
                    size: 18,
                  ),
                ],
              ),
            ),
            if (widget.isExpanded) ...[
              Divider(color: AppColors.dark.border, height: 1),
              _buildSetsTable(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSetsTable() {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              children: [
                SizedBox(
                  width: 50,
                  child: Text(
                    'SET',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.dark.textTertiary,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'PREVIOUS',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.dark.textTertiary,
                    ),
                  ),
                ),
                SizedBox(
                  width: 70,
                  child: Text(
                    'LBS',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.dark.textTertiary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(
                  width: 70,
                  child: Text(
                    'REPS',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.dark.textTertiary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(width: 50),
              ],
            ),
          ),
          // Sets
          ...widget.exercise.sets.asMap().entries.map((entry) {
            final index = entry.key;
            final set = entry.value;

            return _SetRow(
              setNumber: index + 1,
              set: set,
              previousSet: '${set.weight} × ${set.reps}',
              onComplete: () => widget.onSetComplete(index),
            );
          }),
          // Add set button
          const SizedBox(height: AppSpacing.sm),
          GestureDetector(
            onTap: () {
              // TODO: Add set
              HapticService.light();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColors.dark.border,
                  style: BorderStyle.solid,
                ),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Iconsax.add,
                    color: AppColors.dark.textTertiary,
                    size: 18,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'Add Set',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.dark.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SetRow extends StatefulWidget {
  final int setNumber;
  final ExerciseSet set;
  final String previousSet;
  final VoidCallback onComplete;

  const _SetRow({
    required this.setNumber,
    required this.set,
    required this.previousSet,
    required this.onComplete,
  });

  @override
  State<_SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<_SetRow> {
  late TextEditingController _weightController;
  late TextEditingController _repsController;

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController(text: widget.set.weight.toString());
    _repsController = TextEditingController(text: widget.set.reps.toString());
  }

  @override
  void dispose() {
    _weightController.dispose();
    _repsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: widget.set.isCompleted
            ? AppColors.semantic.success.withOpacity(0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 50,
            child: Text(
              '${widget.setNumber}',
              style: AppTypography.labelMedium.copyWith(
                color: widget.set.isCompleted
                    ? AppColors.semantic.success
                    : AppColors.dark.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              widget.previousSet,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.dark.textTertiary,
              ),
            ),
          ),
          SizedBox(
            width: 70,
            child: _buildInputField(_weightController, widget.set.isCompleted),
          ),
          SizedBox(
            width: 70,
            child: _buildInputField(_repsController, widget.set.isCompleted),
          ),
          SizedBox(
            width: 50,
            child: GestureDetector(
              onTap: widget.set.isCompleted ? null : widget.onComplete,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: widget.set.isCompleted
                      ? AppColors.semantic.success
                      : AppColors.dark.surfaceLight,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Icon(
                  widget.set.isCompleted ? Iconsax.tick_circle5 : Iconsax.tick_circle,
                  color: widget.set.isCompleted
                      ? Colors.white
                      : AppColors.dark.textTertiary,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField(TextEditingController controller, bool isCompleted) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: TextField(
        controller: controller,
        enabled: !isCompleted,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        style: AppTypography.labelMedium.copyWith(
          color: isCompleted
              ? AppColors.semantic.success
              : AppColors.dark.textPrimary,
        ),
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            vertical: AppSpacing.sm,
            horizontal: AppSpacing.xs,
          ),
          filled: true,
          fillColor: isCompleted
              ? Colors.transparent
              : AppColors.dark.background,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

class _RestAdjustButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _RestAdjustButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticService.light();
        onTap();
      },
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.dark.surfaceLight,
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        ),
        child: Icon(
          icon,
          color: AppColors.dark.textPrimary,
          size: 20,
        ),
      ),
    );
  }
}
