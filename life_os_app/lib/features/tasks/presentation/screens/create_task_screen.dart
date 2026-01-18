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

class CreateTaskScreen extends ConsumerStatefulWidget {
  const CreateTaskScreen({super.key});

  @override
  ConsumerState<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends ConsumerState<CreateTaskScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  TaskLane _lane = TaskLane.now;
  TaskPriority _priority = TaskPriority.medium;
  TaskEffort _effort = TaskEffort.medium;
  DateTime? _dueDate;
  List<String> _tags = [];
  String? _category;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _createTask() async {
    if (_titleController.text.trim().isEmpty) {
      AppToast.error(context, 'Please enter a task title');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final task = TaskModel(
        id: '',
        userId: '',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isNotEmpty
            ? _descriptionController.text.trim()
            : null,
        lane: _lane,
        priority: _priority,
        effort: _effort,
        dueDate: _dueDate,
        tags: _tags,
        category: _category,
      );

      await ref.read(tasksRepositoryProvider).createTask(task);

      if (mounted) {
        HapticFeedback.mediumImpact();
        AppToast.success(context, 'Task created!');
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        AppToast.error(context, 'Failed to create task');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _selectDueDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: isDark
                ? const ColorScheme.dark(
                    primary: AppColors.primary,
                    surface: AppColors.darkSurface,
                  )
                : const ColorScheme.light(
                    primary: AppColors.primary,
                    surface: AppColors.lightSurface,
                  ),
          ),
          child: child!,
        );
      },
    );

    if (date != null) {
      setState(() => _dueDate = date);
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
          'New Task',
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
            // Title
            AppTextField(
              label: 'Task',
              hint: 'What needs to be done?',
              controller: _titleController,
              autofocus: true,
            )
                .animate()
                .fadeIn(duration: 200.ms),

            AppSpacing.vGapLg,

            // Description
            AppTextField(
              label: 'Description (optional)',
              hint: 'Add more details...',
              controller: _descriptionController,
              maxLines: 3,
            )
                .animate(delay: 50.ms)
                .fadeIn(duration: 200.ms),

            AppSpacing.vGapXl,

            // Lane
            Text(
              'Lane',
              style: AppTypography.labelMedium(
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            )
                .animate(delay: 100.ms)
                .fadeIn(duration: 200.ms),
            AppSpacing.vGapSm,
            Row(
              children: TaskLane.values.where((l) => l != TaskLane.done).map((lane) {
                final isSelected = lane == _lane;
                final label = lane.name.toUpperCase();
                final icon = switch (lane) {
                  TaskLane.now => Iconsax.flash_1,
                  TaskLane.next => Iconsax.clock,
                  TaskLane.later => Iconsax.calendar,
                  TaskLane.done => Iconsax.tick_circle,
                };

                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      setState(() => _lane = lane);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: AppSpacing.sm),
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withOpacity(0.1)
                            : (isDark
                                ? AppColors.darkSurfaceElevated
                                : AppColors.lightSurfaceElevated),
                        borderRadius: AppSpacing.borderRadiusMd,
                        border: isSelected
                            ? Border.all(color: AppColors.primary, width: 2)
                            : Border.all(
                                color: isDark
                                    ? AppColors.darkBorder
                                    : AppColors.lightBorder,
                              ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            icon,
                            size: AppSpacing.iconMd,
                            color: isSelected
                                ? AppColors.primary
                                : (isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary),
                          ),
                          AppSpacing.vGapXs,
                          Text(
                            label,
                            style: AppTypography.labelSmall(
                              color: isSelected
                                  ? AppColors.primary
                                  : (isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            )
                .animate(delay: 100.ms)
                .fadeIn(duration: 200.ms),

            AppSpacing.vGapXl,

            // Priority
            Text(
              'Priority',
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
              children: TaskPriority.values.map((priority) {
                final isSelected = priority == _priority;
                final label = priority.name[0].toUpperCase() + priority.name.substring(1);
                final color = switch (priority) {
                  TaskPriority.low => AppColors.info,
                  TaskPriority.medium => AppColors.success,
                  TaskPriority.high => AppColors.warning,
                  TaskPriority.urgent => AppColors.error,
                };

                return GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    setState(() => _priority = priority);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? color.withOpacity(0.1)
                          : (isDark
                              ? AppColors.darkSurfaceElevated
                              : AppColors.lightSurfaceElevated),
                      borderRadius: AppSpacing.borderRadiusFull,
                      border: isSelected
                          ? Border.all(color: color, width: 2)
                          : Border.all(
                              color: isDark
                                  ? AppColors.darkBorder
                                  : AppColors.lightBorder,
                            ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        AppSpacing.hGapSm,
                        Text(
                          label,
                          style: AppTypography.labelMedium(
                            color: isSelected
                                ? color
                                : (isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.lightTextPrimary),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            )
                .animate(delay: 150.ms)
                .fadeIn(duration: 200.ms),

            AppSpacing.vGapXl,

            // Effort
            Text(
              'Effort',
              style: AppTypography.labelMedium(
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            )
                .animate(delay: 200.ms)
                .fadeIn(duration: 200.ms),
            AppSpacing.vGapSm,
            Row(
              children: TaskEffort.values.map((effort) {
                final isSelected = effort == _effort;
                final label = switch (effort) {
                  TaskEffort.small => 'S (~15m)',
                  TaskEffort.medium => 'M (~45m)',
                  TaskEffort.large => 'L (~2h+)',
                };

                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      setState(() => _effort = effort);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: AppSpacing.sm),
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withOpacity(0.1)
                            : (isDark
                                ? AppColors.darkSurfaceElevated
                                : AppColors.lightSurfaceElevated),
                        borderRadius: AppSpacing.borderRadiusMd,
                        border: isSelected
                            ? Border.all(color: AppColors.primary, width: 2)
                            : Border.all(
                                color: isDark
                                    ? AppColors.darkBorder
                                    : AppColors.lightBorder,
                              ),
                      ),
                      child: Center(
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
                    ),
                  ),
                );
              }).toList(),
            )
                .animate(delay: 200.ms)
                .fadeIn(duration: 200.ms),

            AppSpacing.vGapXl,

            // Due Date
            GestureDetector(
              onTap: _selectDueDate,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceElevated
                      : AppColors.lightSurfaceElevated,
                  borderRadius: AppSpacing.borderRadiusMd,
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Iconsax.calendar,
                      size: AppSpacing.iconMd,
                      color: _dueDate != null
                          ? AppColors.primary
                          : (isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary),
                    ),
                    AppSpacing.hGapMd,
                    Expanded(
                      child: Text(
                        _dueDate != null
                            ? '${_dueDate!.month}/${_dueDate!.day}/${_dueDate!.year}'
                            : 'Add due date',
                        style: AppTypography.bodyMedium(
                          color: _dueDate != null
                              ? (isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary)
                              : (isDark
                                  ? AppColors.darkTextTertiary
                                  : AppColors.lightTextTertiary),
                        ),
                      ),
                    ),
                    if (_dueDate != null)
                      GestureDetector(
                        onTap: () => setState(() => _dueDate = null),
                        child: Icon(
                          Icons.close_rounded,
                          size: AppSpacing.iconMd,
                          color: isDark
                              ? AppColors.darkTextTertiary
                              : AppColors.lightTextTertiary,
                        ),
                      ),
                  ],
                ),
              ),
            )
                .animate(delay: 250.ms)
                .fadeIn(duration: 200.ms),

            AppSpacing.vGapXxl,

            // Create Button
            AppButton(
              label: 'Create Task',
              onPressed: _isLoading ? null : _createTask,
              isLoading: _isLoading,
            )
                .animate(delay: 300.ms)
                .fadeIn(duration: 200.ms),

            SizedBox(height: MediaQuery.of(context).padding.bottom + AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}
