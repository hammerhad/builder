import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../shared/domain/models/journal_model.dart';

/// Quick 15-second mood check-in bottom sheet
class MoodCheckinSheet extends ConsumerStatefulWidget {
  final VoidCallback? onComplete;

  const MoodCheckinSheet({super.key, this.onComplete});

  static Future<void> show(BuildContext context, {VoidCallback? onComplete}) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => MoodCheckinSheet(onComplete: onComplete),
    );
  }

  @override
  ConsumerState<MoodCheckinSheet> createState() => _MoodCheckinSheetState();
}

class _MoodCheckinSheetState extends ConsumerState<MoodCheckinSheet>
    with SingleTickerProviderStateMixin {
  int? _selectedMood;
  String? _selectedEnergy;
  List<String> _selectedFactors = [];
  int _step = 0; // 0 = mood, 1 = energy, 2 = factors

  late AnimationController _progressController;

  final _energyLevels = ['Exhausted', 'Low', 'Normal', 'Good', 'Energized'];
  final _factors = [
    ('Sleep', Iconsax.moon),
    ('Exercise', Iconsax.weight),
    ('Work', Iconsax.briefcase),
    ('Social', Iconsax.people),
    ('Weather', Iconsax.sun_1),
    ('Food', Iconsax.coffee),
    ('Stress', Iconsax.warning_2),
    ('Health', Iconsax.heart),
  ];

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..forward();

    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _autoSubmit();
      }
    });
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  void _autoSubmit() {
    if (_selectedMood != null) {
      _submit();
    }
  }

  void _submit() {
    final entry = MoodEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      mood: _selectedMood ?? 3,
      energy: _energyLevels.indexOf(_selectedEnergy ?? 'Normal') + 1,
      factors: _selectedFactors,
    );

    // TODO: Save to repository
    HapticService.success();
    AppToast.success(context, 'Mood logged! Keep it up');
    widget.onComplete?.call();
    Navigator.pop(context);
  }

  void _nextStep() {
    if (_step < 2) {
      setState(() => _step++);
      HapticService.light();
    } else {
      _submit();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: BoxDecoration(
        color: AppColors.dark.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      child: Column(
        children: [
          _buildProgressBar(),
          _buildHeader(),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _buildStepContent(),
            ),
          ),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return AnimatedBuilder(
      animation: _progressController,
      builder: (context, child) {
        return Container(
          height: 4,
          margin: const EdgeInsets.only(top: AppSpacing.md),
          child: LinearProgressIndicator(
            value: _progressController.value,
            backgroundColor: AppColors.dark.border,
            valueColor: AlwaysStoppedAnimation(
              AppColors.brand.primary.withOpacity(0.5),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    final titles = [
      'How are you feeling?',
      'Energy level?',
      'What\'s influencing your mood?',
    ];

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (index) {
              final isActive = index == _step;
              final isCompleted = index < _step;

              return Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: isActive ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isCompleted || isActive
                          ? AppColors.brand.primary
                          : AppColors.dark.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  if (index < 2) const SizedBox(width: AppSpacing.sm),
                ],
              );
            }),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            titles[_step],
            style: AppTypography.headingMedium.copyWith(
              color: AppColors.dark.textPrimary,
            ),
          ).animate(key: ValueKey(_step)).fadeIn().slideY(begin: 0.1, end: 0),
        ],
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_step) {
      case 0:
        return _buildMoodStep();
      case 1:
        return _buildEnergyStep();
      case 2:
        return _buildFactorsStep();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildMoodStep() {
    return Padding(
      key: const ValueKey('mood'),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(5, (index) {
          final mood = index + 1;
          final isSelected = mood == _selectedMood;
          final emoji = _getMoodEmoji(mood);
          final label = _getMoodLabel(mood);

          return GestureDetector(
            onTap: () {
              setState(() => _selectedMood = mood);
              HapticService.medium();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutBack,
              transform: Matrix4.identity()
                ..scale(isSelected ? 1.1 : 1.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.getMoodColor(mood).withOpacity(0.2)
                          : AppColors.dark.background,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.getMoodColor(mood)
                            : AppColors.dark.border,
                        width: isSelected ? 3 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.getMoodColor(mood).withOpacity(0.3),
                                blurRadius: 12,
                                spreadRadius: 2,
                              ),
                            ]
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        emoji,
                        style: TextStyle(fontSize: isSelected ? 32 : 28),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    label,
                    style: AppTypography.labelSmall.copyWith(
                      color: isSelected
                          ? AppColors.getMoodColor(mood)
                          : AppColors.dark.textTertiary,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ).animate(delay: Duration(milliseconds: index * 50))
            .fadeIn()
            .scale(begin: const Offset(0.8, 0.8));
        }),
      ),
    );
  }

  Widget _buildEnergyStep() {
    return Padding(
      key: const ValueKey('energy'),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: _energyLevels.map((energy) {
              final isSelected = energy == _selectedEnergy;
              final index = _energyLevels.indexOf(energy);
              final icon = _getEnergyIcon(index);

              return GestureDetector(
                onTap: () {
                  setState(() => _selectedEnergy = energy);
                  HapticService.light();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 64,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.brand.primary.withOpacity(0.1)
                        : AppColors.dark.background,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.brand.primary
                          : AppColors.dark.border,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        icon,
                        color: isSelected
                            ? AppColors.brand.primary
                            : AppColors.dark.textTertiary,
                        size: 24,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        energy,
                        style: AppTypography.labelSmall.copyWith(
                          color: isSelected
                              ? AppColors.brand.primary
                              : AppColors.dark.textSecondary,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ).animate(delay: Duration(milliseconds: index * 50))
                .fadeIn()
                .slideY(begin: 0.1, end: 0);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFactorsStep() {
    return Padding(
      key: const ValueKey('factors'),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        children: [
          Text(
            'Select all that apply (optional)',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.dark.textTertiary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.center,
            children: _factors.asMap().entries.map((entry) {
              final factor = entry.value.$1;
              final icon = entry.value.$2;
              final isSelected = _selectedFactors.contains(factor);

              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      _selectedFactors.remove(factor);
                    } else {
                      _selectedFactors.add(factor);
                    }
                  });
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
                        ? AppColors.brand.primary.withOpacity(0.1)
                        : AppColors.dark.background,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.brand.primary
                          : AppColors.dark.border,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        size: 16,
                        color: isSelected
                            ? AppColors.brand.primary
                            : AppColors.dark.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        factor,
                        style: AppTypography.labelSmall.copyWith(
                          color: isSelected
                              ? AppColors.brand.primary
                              : AppColors.dark.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ).animate(delay: Duration(milliseconds: entry.key * 30))
                .fadeIn()
                .scale(begin: const Offset(0.9, 0.9));
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    final canProceed = _step == 0
        ? _selectedMood != null
        : _step == 1
            ? _selectedEnergy != null
            : true; // Factors are optional

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          if (_step > 0)
            Expanded(
              child: AppButton(
                label: 'Back',
                variant: AppButtonVariant.secondary,
                onPressed: () {
                  setState(() => _step--);
                  HapticService.light();
                },
              ),
            ),
          if (_step > 0) const SizedBox(width: AppSpacing.md),
          Expanded(
            flex: 2,
            child: AppButton(
              label: _step == 2 ? 'Done' : 'Continue',
              enabled: canProceed,
              onPressed: canProceed ? _nextStep : null,
            ),
          ),
        ],
      ),
    );
  }

  String _getMoodEmoji(int mood) {
    switch (mood) {
      case 1:
        return '😔';
      case 2:
        return '😕';
      case 3:
        return '😐';
      case 4:
        return '😊';
      case 5:
        return '😄';
      default:
        return '😐';
    }
  }

  String _getMoodLabel(int mood) {
    switch (mood) {
      case 1:
        return 'Bad';
      case 2:
        return 'Meh';
      case 3:
        return 'Okay';
      case 4:
        return 'Good';
      case 5:
        return 'Great';
      default:
        return 'Okay';
    }
  }

  IconData _getEnergyIcon(int index) {
    switch (index) {
      case 0:
        return Iconsax.battery_empty;
      case 1:
        return Iconsax.battery_empty_1;
      case 2:
        return Iconsax.battery_charging;
      case 3:
        return Iconsax.battery_full;
      case 4:
        return Iconsax.flash;
      default:
        return Iconsax.battery_charging;
    }
  }
}
