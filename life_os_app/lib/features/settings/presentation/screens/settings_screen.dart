import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/services/haptic_service.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _darkMode = true;
  bool _notifications = true;
  bool _haptics = true;
  bool _soundEffects = false;
  bool _weekStartsMonday = true;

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
          'Settings',
          style: AppTypography.headingSmall.copyWith(
            color: AppColors.dark.textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileSection(),
            const SizedBox(height: AppSpacing.lg),
            _buildSubscriptionCard(),
            const SizedBox(height: AppSpacing.lg),
            _buildSection('Appearance', [
              _SettingsTile(
                icon: Iconsax.moon,
                title: 'Dark Mode',
                subtitle: 'Use dark theme',
                trailing: _buildSwitch(_darkMode, (value) {
                  setState(() => _darkMode = value);
                }),
              ),
              _SettingsTile(
                icon: Iconsax.colorfilter,
                title: 'Theme Color',
                subtitle: 'Purple',
                onTap: () => _showThemeColorPicker(),
                showArrow: true,
              ),
              _SettingsTile(
                icon: Iconsax.text,
                title: 'Font Size',
                subtitle: 'Medium',
                onTap: () {},
                showArrow: true,
              ),
            ]),
            _buildSection('Preferences', [
              _SettingsTile(
                icon: Iconsax.calendar,
                title: 'Week Starts On',
                subtitle: _weekStartsMonday ? 'Monday' : 'Sunday',
                trailing: _buildSwitch(_weekStartsMonday, (value) {
                  setState(() => _weekStartsMonday = value);
                }),
              ),
              _SettingsTile(
                icon: Iconsax.clock,
                title: 'Time Format',
                subtitle: '12-hour',
                onTap: () {},
                showArrow: true,
              ),
              _SettingsTile(
                icon: Iconsax.flag,
                title: 'Default Priority',
                subtitle: 'Medium',
                onTap: () {},
                showArrow: true,
              ),
            ]),
            _buildSection('Notifications', [
              _SettingsTile(
                icon: Iconsax.notification,
                title: 'Push Notifications',
                subtitle: 'Receive daily reminders',
                trailing: _buildSwitch(_notifications, (value) {
                  setState(() => _notifications = value);
                }),
              ),
              _SettingsTile(
                icon: Iconsax.timer,
                title: 'Reminder Time',
                subtitle: '9:00 AM',
                onTap: () => _showTimePicker(),
                showArrow: true,
                enabled: _notifications,
              ),
              _SettingsTile(
                icon: Iconsax.calendar_tick,
                title: 'Weekly Summary',
                subtitle: 'Every Sunday at 8:00 PM',
                onTap: () {},
                showArrow: true,
                enabled: _notifications,
              ),
            ]),
            _buildSection('Feedback', [
              _SettingsTile(
                icon: Iconsax.mobile,
                title: 'Haptic Feedback',
                subtitle: 'Vibration on interactions',
                trailing: _buildSwitch(_haptics, (value) {
                  setState(() => _haptics = value);
                  if (value) HapticService.medium();
                }),
              ),
              _SettingsTile(
                icon: Iconsax.volume_high,
                title: 'Sound Effects',
                subtitle: 'Play sounds on completion',
                trailing: _buildSwitch(_soundEffects, (value) {
                  setState(() => _soundEffects = value);
                }),
              ),
            ]),
            _buildSection('Data', [
              _SettingsTile(
                icon: Iconsax.export,
                title: 'Export Data',
                subtitle: 'Download your data as JSON',
                onTap: () => _exportData(),
                showArrow: true,
              ),
              _SettingsTile(
                icon: Iconsax.import,
                title: 'Import Data',
                subtitle: 'Restore from backup',
                onTap: () {},
                showArrow: true,
              ),
              _SettingsTile(
                icon: Iconsax.trash,
                title: 'Clear All Data',
                subtitle: 'Delete all habits and entries',
                onTap: () => _showClearDataConfirmation(),
                textColor: AppColors.semantic.error,
              ),
            ]),
            _buildSection('Support', [
              _SettingsTile(
                icon: Iconsax.message_question,
                title: 'Help & FAQ',
                onTap: () {},
                showArrow: true,
              ),
              _SettingsTile(
                icon: Iconsax.message,
                title: 'Contact Support',
                onTap: () {},
                showArrow: true,
              ),
              _SettingsTile(
                icon: Iconsax.star,
                title: 'Rate the App',
                onTap: () {},
                showArrow: true,
              ),
              _SettingsTile(
                icon: Iconsax.share,
                title: 'Share with Friends',
                onTap: () {},
                showArrow: true,
              ),
            ]),
            _buildSection('About', [
              _SettingsTile(
                icon: Iconsax.info_circle,
                title: 'Version',
                subtitle: '1.0.0 (Build 1)',
              ),
              _SettingsTile(
                icon: Iconsax.document,
                title: 'Privacy Policy',
                onTap: () {},
                showArrow: true,
              ),
              _SettingsTile(
                icon: Iconsax.document_text,
                title: 'Terms of Service',
                onTap: () {},
                showArrow: true,
              ),
              _SettingsTile(
                icon: Iconsax.code,
                title: 'Open Source Licenses',
                onTap: () {},
                showArrow: true,
              ),
            ]),
            const SizedBox(height: AppSpacing.xl),
            Center(
              child: AppButton(
                label: 'Sign Out',
                icon: Iconsax.logout,
                variant: AppButtonVariant.secondary,
                onPressed: () => _showSignOutConfirmation(),
              ),
            ),
            const SizedBox(height: AppSpacing.xxxl),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSection() {
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              ),
              child: Center(
                child: Text(
                  'JD',
                  style: AppTypography.headingMedium.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'John Doe',
                    style: AppTypography.headingSmall.copyWith(
                      color: AppColors.dark.textPrimary,
                    ),
                  ),
                  Text(
                    'john@example.com',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.dark.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                Iconsax.edit_2,
                color: AppColors.dark.textSecondary,
              ),
              onPressed: () {},
            ),
          ],
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.1, end: 0);
  }

  Widget _buildSubscriptionCard() {
    return GestureDetector(
      onTap: () => context.push('/paywall'),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: const Icon(
                Iconsax.crown5,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Life OS Pro',
                    style: AppTypography.labelLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Unlock all features',
                    style: AppTypography.bodySmall.copyWith(
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Iconsax.arrow_right_3,
              color: Colors.white.withOpacity(0.8),
            ),
          ],
        ),
      ),
    ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.1, end: 0);
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.sm,
            bottom: AppSpacing.sm,
            top: AppSpacing.md,
          ),
          child: Text(
            title.toUpperCase(),
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.dark.textTertiary,
              letterSpacing: 1.2,
            ),
          ),
        ),
        AppCard(
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildSwitch(bool value, Function(bool) onChanged) {
    return Switch.adaptive(
      value: value,
      onChanged: onChanged,
      activeColor: AppColors.brand.primary,
    );
  }

  void _showThemeColorPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.dark.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Theme Color',
              style: AppTypography.headingSmall.copyWith(
                color: AppColors.dark.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                _ColorOption(color: AppColors.brand.primary, isSelected: true),
                _ColorOption(color: AppColors.habit.cyan),
                _ColorOption(color: AppColors.habit.emerald),
                _ColorOption(color: AppColors.habit.rose),
                _ColorOption(color: AppColors.habit.amber),
                _ColorOption(color: AppColors.habit.indigo),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  void _showTimePicker() async {
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppColors.brand.primary,
              surface: AppColors.dark.surface,
            ),
          ),
          child: child!,
        );
      },
    );

    if (time != null) {
      AppToast.success(context, 'Reminder set for ${time.format(context)}');
    }
  }

  void _exportData() {
    AppToast.success(context, 'Data exported successfully');
  }

  void _showClearDataConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.dark.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        title: Text(
          'Clear All Data?',
          style: AppTypography.headingSmall.copyWith(
            color: AppColors.dark.textPrimary,
          ),
        ),
        content: Text(
          'This will permanently delete all your habits, tasks, journal entries, and settings. This action cannot be undone.',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.dark.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.dark.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              AppToast.success(context, 'All data cleared');
            },
            child: Text(
              'Clear Data',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.semantic.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSignOutConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.dark.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        title: Text(
          'Sign Out?',
          style: AppTypography.headingSmall.copyWith(
            color: AppColors.dark.textPrimary,
          ),
        ),
        content: Text(
          'Are you sure you want to sign out?',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.dark.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.dark.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.go('/auth');
            },
            child: Text(
              'Sign Out',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.semantic.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showArrow;
  final bool enabled;
  final Color? textColor;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showArrow = false,
    this.enabled = true,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: (textColor ?? AppColors.dark.textSecondary).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Icon(
                    icon,
                    color: textColor ?? AppColors.dark.textSecondary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.labelMedium.copyWith(
                          color: textColor ?? AppColors.dark.textPrimary,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.dark.textTertiary,
                          ),
                        ),
                    ],
                  ),
                ),
                if (trailing != null) trailing!,
                if (showArrow)
                  Icon(
                    Iconsax.arrow_right_3,
                    color: AppColors.dark.textTertiary,
                    size: 18,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorOption extends StatelessWidget {
  final Color color;
  final bool isSelected;

  const _ColorOption({
    required this.color,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticService.light();
        Navigator.pop(context);
      },
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: isSelected
              ? Border.all(color: Colors.white, width: 3)
              : null,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.5),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: isSelected
            ? const Icon(Iconsax.tick_circle5, color: Colors.white, size: 20)
            : null,
      ),
    );
  }
}
