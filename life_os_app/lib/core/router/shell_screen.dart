import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import '../theme/theme.dart';

/// Bottom navigation index provider
final bottomNavIndexProvider = StateProvider<int>((ref) => 0);

/// Shell screen with bottom navigation
class ShellScreen extends ConsumerStatefulWidget {
  final Widget child;

  const ShellScreen({
    super.key,
    required this.child,
  });

  @override
  ConsumerState<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends ConsumerState<ShellScreen> {
  final List<_NavItem> _navItems = const [
    _NavItem(
      icon: Iconsax.home_2,
      activeIcon: Iconsax.home_25,
      label: 'Home',
      path: '/dashboard',
    ),
    _NavItem(
      icon: Iconsax.tick_square,
      activeIcon: Iconsax.tick_square5,
      label: 'Habits',
      path: '/habits',
    ),
    _NavItem(
      icon: Iconsax.task_square,
      activeIcon: Iconsax.task_square5,
      label: 'Tasks',
      path: '/tasks',
    ),
    _NavItem(
      icon: Iconsax.weight,
      activeIcon: Iconsax.weight5,
      label: 'Gym',
      path: '/gym',
    ),
    _NavItem(
      icon: Iconsax.chart_2,
      activeIcon: Iconsax.chart_215,
      label: 'Analytics',
      path: '/analytics',
    ),
  ];

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    for (var i = 0; i < _navItems.length; i++) {
      if (location.startsWith(_navItems[i].path)) {
        return i;
      }
    }
    return 0;
  }

  void _onItemTapped(int index) {
    HapticFeedback.lightImpact();
    context.go(_navItems[index].path);
    ref.read(bottomNavIndexProvider.notifier).state = index;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedIndex = _calculateSelectedIndex(context);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: widget.child,
      extendBody: true,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkSurface.withOpacity(0.95)
              : AppColors.lightSurface.withOpacity(0.95),
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              width: 0.5,
            ),
          ),
        ),
        child: SafeArea(
          child: Container(
            height: AppSpacing.bottomNavHeight,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_navItems.length, (index) {
                final item = _navItems[index];
                final isSelected = index == selectedIndex;

                return _NavBarItem(
                  item: item,
                  isSelected: isSelected,
                  onTap: () => _onItemTapped(index),
                  isDark: isDark,
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String path;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.path,
  });
}

class _NavBarItem extends StatelessWidget {
  final _NavItem item;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDark;

  const _NavBarItem({
    required this.item,
    required this.isSelected,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: AppSpacing.borderRadiusFull,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                isSelected ? item.activeIcon : item.icon,
                key: ValueKey(isSelected),
                size: AppSpacing.bottomNavIconSize,
                color: isSelected
                    ? AppColors.primary
                    : (isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.lightTextTertiary),
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: AppTypography.labelSmall(
                color: isSelected
                    ? AppColors.primary
                    : (isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.lightTextTertiary),
              ),
              child: Text(item.label),
            ),
          ],
        ),
      ),
    );
  }
}
