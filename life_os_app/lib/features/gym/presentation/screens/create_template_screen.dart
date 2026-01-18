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
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../shared/domain/models/workout_model.dart';

class CreateTemplateScreen extends ConsumerStatefulWidget {
  const CreateTemplateScreen({super.key});

  @override
  ConsumerState<CreateTemplateScreen> createState() => _CreateTemplateScreenState();
}

class _CreateTemplateScreenState extends ConsumerState<CreateTemplateScreen> {
  final _nameController = TextEditingController();
  final _exercises = <_TemplateExercise>[];
  String _selectedCategory = 'Push';

  final _categories = ['Push', 'Pull', 'Legs', 'Upper', 'Lower', 'Full Body', 'Cardio', 'Custom'];

  final _exerciseDatabase = [
    _ExerciseOption('Bench Press', 'Chest', Iconsax.weight),
    _ExerciseOption('Incline Dumbbell Press', 'Chest', Iconsax.weight),
    _ExerciseOption('Cable Flyes', 'Chest', Iconsax.weight),
    _ExerciseOption('Overhead Press', 'Shoulders', Iconsax.weight),
    _ExerciseOption('Lateral Raises', 'Shoulders', Iconsax.weight),
    _ExerciseOption('Tricep Pushdowns', 'Triceps', Iconsax.weight),
    _ExerciseOption('Skull Crushers', 'Triceps', Iconsax.weight),
    _ExerciseOption('Pull Ups', 'Back', Iconsax.weight),
    _ExerciseOption('Barbell Rows', 'Back', Iconsax.weight),
    _ExerciseOption('Lat Pulldowns', 'Back', Iconsax.weight),
    _ExerciseOption('Face Pulls', 'Back', Iconsax.weight),
    _ExerciseOption('Bicep Curls', 'Biceps', Iconsax.weight),
    _ExerciseOption('Hammer Curls', 'Biceps', Iconsax.weight),
    _ExerciseOption('Squats', 'Legs', Iconsax.weight),
    _ExerciseOption('Romanian Deadlifts', 'Legs', Iconsax.weight),
    _ExerciseOption('Leg Press', 'Legs', Iconsax.weight),
    _ExerciseOption('Leg Curls', 'Legs', Iconsax.weight),
    _ExerciseOption('Calf Raises', 'Legs', Iconsax.weight),
    _ExerciseOption('Deadlifts', 'Full Body', Iconsax.weight),
    _ExerciseOption('Planks', 'Core', Iconsax.weight),
    _ExerciseOption('Running', 'Cardio', Iconsax.activity),
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _saveTemplate() {
    if (_nameController.text.isEmpty) {
      AppToast.error(context, 'Please enter a template name');
      return;
    }

    if (_exercises.isEmpty) {
      AppToast.error(context, 'Add at least one exercise');
      return;
    }

    final template = WorkoutTemplate(
      id: const Uuid().v4(),
      name: _nameController.text,
      category: _selectedCategory,
      exercises: _exercises.map((e) => Exercise(
        id: const Uuid().v4(),
        name: e.name,
        muscleGroup: e.muscleGroup,
        sets: List.generate(
          e.targetSets,
          (_) => ExerciseSet(reps: e.targetReps, weight: 0),
        ),
        targetSets: e.targetSets,
        targetReps: e.targetReps,
      )).toList(),
      createdAt: DateTime.now(),
    );

    // TODO: Save to repository
    HapticService.success();
    AppToast.success(context, 'Template created!');
    context.pop(template);
  }

  void _showAddExerciseSheet() {
    AppBottomSheet.show(
      context: context,
      title: 'Add Exercise',
      child: _ExercisePickerSheet(
        exercises: _exerciseDatabase,
        onSelect: (exercise) {
          setState(() {
            _exercises.add(_TemplateExercise(
              name: exercise.name,
              muscleGroup: exercise.muscleGroup,
              targetSets: 3,
              targetReps: 10,
            ));
          });
          HapticService.light();
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dark.background,
      appBar: AppBar(
        backgroundColor: AppColors.dark.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Iconsax.arrow_left, color: AppColors.dark.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Create Template',
          style: AppTypography.headingSmall.copyWith(
            color: AppColors.dark.textPrimary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saveTemplate,
            child: Text(
              'Save',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.brand.primary,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildNameField(),
            const SizedBox(height: AppSpacing.lg),
            _buildCategorySelector(),
            const SizedBox(height: AppSpacing.xl),
            _buildExercisesList(),
            const SizedBox(height: AppSpacing.md),
            _buildAddExerciseButton(),
            const SizedBox(height: AppSpacing.xxxl),
          ],
        ),
      ),
    );
  }

  Widget _buildNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Template Name',
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.dark.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          controller: _nameController,
          hintText: 'e.g., Push Day A',
          prefixIcon: Iconsax.document_text,
        ),
      ],
    ).animate().fadeIn().slideY(begin: 0.1, end: 0);
  }

  Widget _buildCategorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category',
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.dark.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: _categories.map((category) {
            final isSelected = category == _selectedCategory;
            return GestureDetector(
              onTap: () {
                setState(() => _selectedCategory = category);
                HapticService.light();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.brand.primary
                      : AppColors.dark.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.brand.primary
                        : AppColors.dark.border,
                  ),
                ),
                child: Text(
                  category,
                  style: AppTypography.labelMedium.copyWith(
                    color: isSelected
                        ? Colors.white
                        : AppColors.dark.textPrimary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.1, end: 0);
  }

  Widget _buildExercisesList() {
    if (_exercises.isEmpty) {
      return AppCard(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            children: [
              Icon(
                Iconsax.weight,
                size: 48,
                color: AppColors.dark.textTertiary,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'No exercises yet',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.dark.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Tap the button below to add exercises',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.dark.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ).animate(delay: 200.ms).fadeIn();
    }

    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _exercises.length,
      onReorder: (oldIndex, newIndex) {
        setState(() {
          if (newIndex > oldIndex) newIndex--;
          final item = _exercises.removeAt(oldIndex);
          _exercises.insert(newIndex, item);
        });
        HapticService.light();
      },
      proxyDecorator: (child, index, animation) {
        return AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            return Material(
              elevation: 8 * animation.value,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              child: child,
            );
          },
          child: child,
        );
      },
      itemBuilder: (context, index) {
        final exercise = _exercises[index];
        return _ExerciseItem(
          key: ValueKey(exercise.hashCode),
          exercise: exercise,
          index: index,
          onUpdate: (updated) {
            setState(() => _exercises[index] = updated);
          },
          onDelete: () {
            setState(() => _exercises.removeAt(index));
            HapticService.light();
          },
        );
      },
    );
  }

  Widget _buildAddExerciseButton() {
    return GestureDetector(
      onTap: _showAddExerciseSheet,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.dark.border,
            style: BorderStyle.solid,
          ),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Iconsax.add,
              color: AppColors.brand.primary,
              size: 22,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Add Exercise',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.brand.primary,
              ),
            ),
          ],
        ),
      ),
    ).animate(delay: 300.ms).fadeIn();
  }
}

class _ExerciseItem extends StatelessWidget {
  final _TemplateExercise exercise;
  final int index;
  final Function(_TemplateExercise) onUpdate;
  final VoidCallback onDelete;

  const _ExerciseItem({
    super.key,
    required this.exercise,
    required this.index,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.dark.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.dark.border),
      ),
      child: Column(
        children: [
          ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.brand.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Icon(
                Iconsax.weight,
                color: AppColors.brand.primary,
                size: 20,
              ),
            ),
            title: Text(
              exercise.name,
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.dark.textPrimary,
              ),
            ),
            subtitle: Text(
              exercise.muscleGroup,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.dark.textTertiary,
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ReorderableDragStartListener(
                  index: index,
                  child: Icon(
                    Iconsax.menu_1,
                    color: AppColors.dark.textTertiary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                GestureDetector(
                  onTap: onDelete,
                  child: Icon(
                    Iconsax.trash,
                    color: AppColors.semantic.error,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _TargetInput(
                    label: 'Sets',
                    value: exercise.targetSets,
                    onChanged: (value) {
                      onUpdate(exercise.copyWith(targetSets: value));
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _TargetInput(
                    label: 'Reps',
                    value: exercise.targetReps,
                    onChanged: (value) {
                      onUpdate(exercise.copyWith(targetReps: value));
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate(delay: Duration(milliseconds: index * 50)).fadeIn().slideX(begin: 0.05);
  }
}

class _TargetInput extends StatelessWidget {
  final String label;
  final int value;
  final Function(int) onChanged;

  const _TargetInput({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.dark.surfaceLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.dark.textTertiary,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {
              if (value > 1) {
                onChanged(value - 1);
                HapticService.light();
              }
            },
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.dark.background,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Icon(
                Iconsax.minus,
                size: 14,
                color: AppColors.dark.textSecondary,
              ),
            ),
          ),
          SizedBox(
            width: 36,
            child: Text(
              '$value',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.dark.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          GestureDetector(
            onTap: () {
              onChanged(value + 1);
              HapticService.light();
            },
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.dark.background,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Icon(
                Iconsax.add,
                size: 14,
                color: AppColors.dark.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExercisePickerSheet extends StatefulWidget {
  final List<_ExerciseOption> exercises;
  final Function(_ExerciseOption) onSelect;

  const _ExercisePickerSheet({
    required this.exercises,
    required this.onSelect,
  });

  @override
  State<_ExercisePickerSheet> createState() => _ExercisePickerSheetState();
}

class _ExercisePickerSheetState extends State<_ExercisePickerSheet> {
  String _searchQuery = '';
  String? _selectedMuscleGroup;

  List<_ExerciseOption> get _filteredExercises {
    return widget.exercises.where((e) {
      final matchesSearch = e.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesMuscle = _selectedMuscleGroup == null ||
          e.muscleGroup == _selectedMuscleGroup;
      return matchesSearch && matchesMuscle;
    }).toList();
  }

  List<String> get _muscleGroups {
    return widget.exercises.map((e) => e.muscleGroup).toSet().toList()..sort();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.7,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: AppTextField(
              hintText: 'Search exercises...',
              prefixIcon: Iconsax.search_normal,
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              children: [
                _FilterChip(
                  label: 'All',
                  isSelected: _selectedMuscleGroup == null,
                  onTap: () => setState(() => _selectedMuscleGroup = null),
                ),
                ..._muscleGroups.map((muscle) => _FilterChip(
                  label: muscle,
                  isSelected: _selectedMuscleGroup == muscle,
                  onTap: () => setState(() => _selectedMuscleGroup = muscle),
                )),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredExercises.length,
              itemBuilder: (context, index) {
                final exercise = _filteredExercises[index];
                return ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.brand.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    ),
                    child: Icon(
                      exercise.icon,
                      color: AppColors.brand.primary,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    exercise.name,
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.dark.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    exercise.muscleGroup,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.dark.textTertiary,
                    ),
                  ),
                  onTap: () => widget.onSelect(exercise),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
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
        margin: const EdgeInsets.only(right: AppSpacing.sm),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brand.primary : AppColors.dark.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
          border: Border.all(
            color: isSelected ? AppColors.brand.primary : AppColors.dark.border,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: isSelected ? Colors.white : AppColors.dark.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _TemplateExercise {
  final String name;
  final String muscleGroup;
  final int targetSets;
  final int targetReps;

  _TemplateExercise({
    required this.name,
    required this.muscleGroup,
    required this.targetSets,
    required this.targetReps,
  });

  _TemplateExercise copyWith({
    String? name,
    String? muscleGroup,
    int? targetSets,
    int? targetReps,
  }) {
    return _TemplateExercise(
      name: name ?? this.name,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      targetSets: targetSets ?? this.targetSets,
      targetReps: targetReps ?? this.targetReps,
    );
  }
}

class _ExerciseOption {
  final String name;
  final String muscleGroup;
  final IconData icon;

  _ExerciseOption(this.name, this.muscleGroup, this.icon);
}
