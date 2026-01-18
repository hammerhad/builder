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

class CreateHabitScreen extends ConsumerStatefulWidget {
  const CreateHabitScreen({super.key});

  @override
  ConsumerState<CreateHabitScreen> createState() => _CreateHabitScreenState();
}

class _CreateHabitScreenState extends ConsumerState<CreateHabitScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedColor = '#6366F1';
  String _selectedIcon = 'tick_circle';
  HabitGoalType _goalType = HabitGoalType.check;
  int _goalValue = 1;
  HabitScheduleType _scheduleType = HabitScheduleType.daily;
  List<int> _customDays = [1, 2, 3, 4, 5, 6, 7];
  String? _category;
  bool _reminderEnabled = false;
  String _reminderTime = '09:00';
  bool _isLoading = false;

  final List<String> _colors = [
    '#6366F1',
    '#8B5CF6',
    '#EC4899',
    '#EF4444',
    '#F97316',
    '#FACC15',
    '#22C55E',
    '#14B8A6',
    '#06B6D4',
    '#3B82F6',
  ];

  final List<_IconOption> _icons = [
    _IconOption('tick_circle', Iconsax.tick_circle),
    _IconOption('heart', Iconsax.heart),
    _IconOption('book', Iconsax.book),
    _IconOption('weight', Iconsax.weight),
    _IconOption('running', Iconsax.activity),
    _IconOption('coffee', Iconsax.coffee),
    _IconOption('moon', Iconsax.moon),
    _IconOption('sun', Iconsax.sun_1),
    _IconOption('music', Iconsax.music),
    _IconOption('water', Iconsax.drop),
    _IconOption('code', Iconsax.code),
    _IconOption('money', Iconsax.money),
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _createHabit() async {
    if (_nameController.text.trim().isEmpty) {
      AppToast.error(context, 'Please enter a habit name');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Check premium limits
      final isPremium = await ref.read(subscriptionRepositoryProvider).isPremium();
      final habits = await ref.read(habitsRepositoryProvider).getHabits();

      if (!isPremium && habits.length >= FeatureGates.freeHabitsLimit) {
        if (mounted) {
          setState(() => _isLoading = false);
          context.push('/paywall?feature=unlimited_habits');
        }
        return;
      }

      final habit = HabitModel(
        id: '',
        userId: '',
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isNotEmpty
            ? _descriptionController.text.trim()
            : null,
        color: _selectedColor,
        icon: _selectedIcon,
        goalType: _goalType,
        goalValue: _goalValue,
        scheduleType: _scheduleType,
        scheduleDays: _scheduleType == HabitScheduleType.custom ? _customDays : [1, 2, 3, 4, 5, 6, 7],
        reminderEnabled: _reminderEnabled,
        reminderTime: _reminderEnabled ? _reminderTime : null,
        category: _category,
      );

      await ref.read(habitsRepositoryProvider).createHabit(habit);

      if (mounted) {
        AppToast.success(context, 'Habit created!');
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        AppToast.error(context, 'Failed to create habit');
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

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          'New Habit',
          style: AppTypography.h5(
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          ),
        ),
        leading: AppIconButton(
          icon: Icons.close_rounded,
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.screenPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Name
            AppTextField(
              label: 'Habit Name',
              hint: 'e.g., Morning workout',
              controller: _nameController,
              autofocus: true,
            )
                .animate()
                .fadeIn(duration: 200.ms),

            AppSpacing.vGapLg,

            // Description (optional)
            AppTextField(
              label: 'Description (optional)',
              hint: 'Why is this habit important?',
              controller: _descriptionController,
              maxLines: 2,
            )
                .animate(delay: 50.ms)
                .fadeIn(duration: 200.ms),

            AppSpacing.vGapXl,

            // Color Selection
            Text(
              'Color',
              style: AppTypography.labelMedium(
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            )
                .animate(delay: 100.ms)
                .fadeIn(duration: 200.ms),
            AppSpacing.vGapSm,
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: _colors.map((color) {
                final isSelected = color == _selectedColor;
                final colorValue = Color(int.parse(color.replaceFirst('#', '0xFF')));

                return GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    setState(() => _selectedColor = color);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colorValue,
                      borderRadius: AppSpacing.borderRadiusMd,
                      border: isSelected
                          ? Border.all(color: Colors.white, width: 3)
                          : null,
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: colorValue.withOpacity(0.5),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white, size: 20)
                        : null,
                  ),
                );
              }).toList(),
            )
                .animate(delay: 100.ms)
                .fadeIn(duration: 200.ms),

            AppSpacing.vGapXl,

            // Icon Selection
            Text(
              'Icon',
              style: AppTypography.labelMedium(
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            )
                .animate(delay: 150.ms)
                .fadeIn(duration: 200.ms),
            AppSpacing.vGapSm,
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: _icons.map((iconOption) {
                final isSelected = iconOption.name == _selectedIcon;
                final selectedColorValue = Color(int.parse(_selectedColor.replaceFirst('#', '0xFF')));

                return GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    setState(() => _selectedIcon = iconOption.name);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? selectedColorValue.withOpacity(0.2)
                          : (isDark
                              ? AppColors.darkSurfaceElevated
                              : AppColors.lightSurfaceElevated),
                      borderRadius: AppSpacing.borderRadiusMd,
                      border: isSelected
                          ? Border.all(color: selectedColorValue, width: 2)
                          : Border.all(
                              color: isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder,
                            ),
                    ),
                    child: Icon(
                      iconOption.icon,
                      color: isSelected
                          ? selectedColorValue
                          : (isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary),
                    ),
                  ),
                );
              }).toList(),
            )
                .animate(delay: 150.ms)
                .fadeIn(duration: 200.ms),

            AppSpacing.vGapXl,

            // Schedule
            Text(
              'Schedule',
              style: AppTypography.labelMedium(
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            )
                .animate(delay: 200.ms)
                .fadeIn(duration: 200.ms),
            AppSpacing.vGapSm,
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: HabitScheduleType.values.map((type) {
                final isSelected = type == _scheduleType;
                final label = switch (type) {
                  HabitScheduleType.daily => 'Every day',
                  HabitScheduleType.weekdays => 'Weekdays',
                  HabitScheduleType.weekends => 'Weekends',
                  HabitScheduleType.custom => 'Custom',
                };

                return GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    setState(() => _scheduleType = type);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withOpacity(0.1)
                          : (isDark
                              ? AppColors.darkSurfaceElevated
                              : AppColors.lightSurfaceElevated),
                      borderRadius: AppSpacing.borderRadiusFull,
                      border: isSelected
                          ? Border.all(color: AppColors.primary, width: 2)
                          : Border.all(
                              color: isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder,
                            ),
                    ),
                    child: Text(
                      label,
                      style: AppTypography.labelMedium(
                        color: isSelected
                            ? AppColors.primary
                            : (isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary),
                      ),
                    ),
                  ),
                );
              }).toList(),
            )
                .animate(delay: 200.ms)
                .fadeIn(duration: 200.ms),

            // Custom days selector
            if (_scheduleType == HabitScheduleType.custom) ...[
              AppSpacing.vGapMd,
              _CustomDaysSelector(
                selectedDays: _customDays,
                onChanged: (days) => setState(() => _customDays = days),
                isDark: isDark,
              )
                  .animate()
                  .fadeIn(duration: 200.ms),
            ],

            AppSpacing.vGapXl,

            // Goal Type
            Text(
              'Goal Type',
              style: AppTypography.labelMedium(
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            )
                .animate(delay: 250.ms)
                .fadeIn(duration: 200.ms),
            AppSpacing.vGapSm,
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: HabitGoalType.values.map((type) {
                final isSelected = type == _goalType;
                final label = switch (type) {
                  HabitGoalType.check => 'Yes/No',
                  HabitGoalType.count => 'Count',
                  HabitGoalType.minutes => 'Minutes',
                };

                return GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    setState(() => _goalType = type);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withOpacity(0.1)
                          : (isDark
                              ? AppColors.darkSurfaceElevated
                              : AppColors.lightSurfaceElevated),
                      borderRadius: AppSpacing.borderRadiusFull,
                      border: isSelected
                          ? Border.all(color: AppColors.primary, width: 2)
                          : Border.all(
                              color: isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder,
                            ),
                    ),
                    child: Text(
                      label,
                      style: AppTypography.labelMedium(
                        color: isSelected
                            ? AppColors.primary
                            : (isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary),
                      ),
                    ),
                  ),
                );
              }).toList(),
            )
                .animate(delay: 250.ms)
                .fadeIn(duration: 200.ms),

            // Goal value (for count/minutes)
            if (_goalType != HabitGoalType.check) ...[
              AppSpacing.vGapMd,
              NumberInput(
                value: _goalValue,
                min: 1,
                max: _goalType == HabitGoalType.minutes ? 480 : 100,
                step: _goalType == HabitGoalType.minutes ? 5 : 1,
                label: _goalType == HabitGoalType.count ? 'Target Count' : 'Target Minutes',
                suffix: _goalType == HabitGoalType.minutes ? 'min' : null,
                onChanged: (value) => setState(() => _goalValue = value),
              )
                  .animate()
                  .fadeIn(duration: 200.ms),
            ],

            AppSpacing.vGapXl,

            // Reminder Toggle
            SwitchListTile(
              value: _reminderEnabled,
              onChanged: (value) {
                HapticFeedback.lightImpact();
                setState(() => _reminderEnabled = value);
              },
              title: Text(
                'Daily Reminder',
                style: AppTypography.bodyMedium(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              subtitle: _reminderEnabled
                  ? Text(
                      'At $_reminderTime',
                      style: AppTypography.bodySmall(
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    )
                  : null,
              contentPadding: EdgeInsets.zero,
            )
                .animate(delay: 300.ms)
                .fadeIn(duration: 200.ms),

            AppSpacing.vGapXxl,

            // Create Button
            AppButton(
              label: 'Create Habit',
              onPressed: _isLoading ? null : _createHabit,
              isLoading: _isLoading,
            )
                .animate(delay: 350.ms)
                .fadeIn(duration: 200.ms),

            SizedBox(height: MediaQuery.of(context).padding.bottom + AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

class _IconOption {
  final String name;
  final IconData icon;

  const _IconOption(this.name, this.icon);
}

class _CustomDaysSelector extends StatelessWidget {
  final List<int> selectedDays;
  final Function(List<int>) onChanged;
  final bool isDark;

  const _CustomDaysSelector({
    required this.selectedDays,
    required this.onChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        final dayNum = index + 1;
        final isSelected = selectedDays.contains(dayNum);

        return GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            final newDays = List<int>.from(selectedDays);
            if (isSelected) {
              newDays.remove(dayNum);
            } else {
              newDays.add(dayNum);
            }
            newDays.sort();
            onChanged(newDays);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary
                  : (isDark
                      ? AppColors.darkSurfaceElevated
                      : AppColors.lightSurfaceElevated),
              borderRadius: AppSpacing.borderRadiusSm,
              border: isSelected
                  ? null
                  : Border.all(
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder,
                    ),
            ),
            child: Center(
              child: Text(
                days[index],
                style: AppTypography.labelMedium(
                  color: isSelected
                      ? Colors.white
                      : (isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
