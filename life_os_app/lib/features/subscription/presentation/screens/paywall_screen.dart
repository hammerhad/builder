import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/custom_loader.dart';
import '../../../../core/services/haptic_service.dart';

class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  int _selectedPlanIndex = 1; // Default to yearly
  bool _isLoading = false;

  final _plans = [
    _SubscriptionPlan(
      id: 'monthly',
      name: 'Monthly',
      price: '\$4.99',
      period: 'per month',
      savings: null,
    ),
    _SubscriptionPlan(
      id: 'yearly',
      name: 'Yearly',
      price: '\$29.99',
      period: 'per year',
      savings: 'Save 50%',
      isPopular: true,
    ),
    _SubscriptionPlan(
      id: 'lifetime',
      name: 'Lifetime',
      price: '\$79.99',
      period: 'one-time',
      savings: 'Best Value',
    ),
  ];

  final _features = [
    _Feature(
      icon: Iconsax.unlimited,
      title: 'Unlimited Habits',
      description: 'Track as many habits as you want',
    ),
    _Feature(
      icon: Iconsax.chart_2,
      title: 'Advanced Analytics',
      description: 'Deep insights and correlations',
    ),
    _Feature(
      icon: Iconsax.calendar,
      title: 'Custom Schedules',
      description: 'Flexible habit scheduling',
    ),
    _Feature(
      icon: Iconsax.cloud,
      title: 'Cloud Backup',
      description: 'Never lose your data',
    ),
    _Feature(
      icon: Iconsax.magic_star,
      title: 'AI Insights',
      description: 'Personalized recommendations',
    ),
    _Feature(
      icon: Iconsax.crown,
      title: 'Priority Support',
      description: 'Get help when you need it',
    ),
  ];

  Future<void> _purchase() async {
    setState(() => _isLoading = true);

    try {
      // Simulate purchase
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        HapticService.success();
        AppToast.success(context, 'Welcome to Life OS Pro! 🎉');
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        AppToast.error(context, 'Purchase failed. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _restore() async {
    setState(() => _isLoading = true);

    try {
      await Future.delayed(const Duration(seconds: 1));

      if (mounted) {
        AppToast.info(context, 'No previous purchases found');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dark.background,
      body: Stack(
        children: [
          // Background gradient
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 300,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.brand.primary.withOpacity(0.3),
                    AppColors.dark.background,
                  ],
                ),
              ),
            ),
          ),
          // Content
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      children: [
                        _buildProBadge(),
                        const SizedBox(height: AppSpacing.lg),
                        _buildFeaturesList(),
                        const SizedBox(height: AppSpacing.xl),
                        _buildPlanSelector(),
                        const SizedBox(height: AppSpacing.lg),
                        _buildTrialInfo(),
                        const SizedBox(height: AppSpacing.xl),
                      ],
                    ),
                  ),
                ),
                _buildFooter(),
              ],
            ),
          ),
          // Loading overlay
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: const Center(child: CustomLoader()),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.dark.surface.withOpacity(0.5),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Icon(
                Iconsax.close_circle,
                color: AppColors.dark.textSecondary,
                size: 24,
              ),
            ),
          ),
          GestureDetector(
            onTap: _restore,
            child: Text(
              'Restore',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.brand.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProBadge() {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            boxShadow: [
              BoxShadow(
                color: AppColors.brand.primary.withOpacity(0.4),
                blurRadius: 24,
                spreadRadius: 4,
              ),
            ],
          ),
          child: const Icon(
            Iconsax.crown5,
            color: Colors.white,
            size: 40,
          ),
        ).animate().scale(
          begin: const Offset(0.5, 0.5),
          curve: Curves.elasticOut,
          duration: 800.ms,
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Life OS Pro',
          style: AppTypography.displayMedium.copyWith(
            color: AppColors.dark.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.2, end: 0),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Unlock your full potential',
          style: AppTypography.bodyLarge.copyWith(
            color: AppColors.dark.textSecondary,
          ),
        ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.2, end: 0),
      ],
    );
  }

  Widget _buildFeaturesList() {
    return Column(
      children: _features.asMap().entries.map((entry) {
        final index = entry.key;
        final feature = entry.value;

        return Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: AppColors.dark.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.brand.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Icon(
                  feature.icon,
                  color: AppColors.brand.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      feature.title,
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.dark.textPrimary,
                      ),
                    ),
                    Text(
                      feature.description,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.dark.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Iconsax.tick_circle5,
                color: AppColors.semantic.success,
                size: 20,
              ),
            ],
          ),
        ).animate(delay: Duration(milliseconds: 400 + (index * 50)))
          .fadeIn()
          .slideX(begin: 0.1, end: 0);
      }).toList(),
    );
  }

  Widget _buildPlanSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.sm, bottom: AppSpacing.sm),
          child: Text(
            'Choose your plan',
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.dark.textPrimary,
            ),
          ),
        ),
        ...List.generate(_plans.length, (index) {
          final plan = _plans[index];
          final isSelected = index == _selectedPlanIndex;

          return GestureDetector(
            onTap: () {
              setState(() => _selectedPlanIndex = index);
              HapticService.light();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.brand.primary.withOpacity(0.1)
                    : AppColors.dark.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(
                  color: isSelected
                      ? AppColors.brand.primary
                      : AppColors.dark.border,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.brand.primary
                            : AppColors.dark.textTertiary,
                        width: 2,
                      ),
                      color: isSelected ? AppColors.brand.primary : Colors.transparent,
                    ),
                    child: isSelected
                        ? const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 16,
                          )
                        : null,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              plan.name,
                              style: AppTypography.labelLarge.copyWith(
                                color: AppColors.dark.textPrimary,
                              ),
                            ),
                            if (plan.isPopular) ...[
                              const SizedBox(width: AppSpacing.sm),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xxs,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.brand.primary,
                                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                                ),
                                child: Text(
                                  'POPULAR',
                                  style: AppTypography.labelSmall.copyWith(
                                    color: Colors.white,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Text(
                          plan.period,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.dark.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        plan.price,
                        style: AppTypography.headingSmall.copyWith(
                          color: AppColors.dark.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (plan.savings != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xxs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.semantic.success.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                          ),
                          child: Text(
                            plan.savings!,
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.semantic.success,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildTrialInfo() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.chart.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: AppColors.chart.blue.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Iconsax.info_circle,
            color: AppColors.chart.blue,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              'Start with a 7-day free trial. Cancel anytime before it ends and you won\'t be charged.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.chart.blue,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    final selectedPlan = _plans[_selectedPlanIndex];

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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppButton(
              label: selectedPlan.id == 'lifetime'
                  ? 'Purchase for ${selectedPlan.price}'
                  : 'Start Free Trial',
              icon: Iconsax.crown5,
              size: AppButtonSize.large,
              isLoading: _isLoading,
              onPressed: _purchase,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {},
                  child: Text(
                    'Terms',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.dark.textTertiary,
                    ),
                  ),
                ),
                Text(
                  ' • ',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.dark.textTertiary,
                  ),
                ),
                GestureDetector(
                  onTap: () {},
                  child: Text(
                    'Privacy',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.dark.textTertiary,
                    ),
                  ),
                ),
                Text(
                  ' • ',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.dark.textTertiary,
                  ),
                ),
                GestureDetector(
                  onTap: _restore,
                  child: Text(
                    'Restore Purchases',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.dark.textTertiary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SubscriptionPlan {
  final String id;
  final String name;
  final String price;
  final String period;
  final String? savings;
  final bool isPopular;

  _SubscriptionPlan({
    required this.id,
    required this.name,
    required this.price,
    required this.period,
    this.savings,
    this.isPopular = false,
  });
}

class _Feature {
  final IconData icon;
  final String title;
  final String description;

  _Feature({
    required this.icon,
    required this.title,
    required this.description,
  });
}
