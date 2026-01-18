import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/theme.dart';

/// Premium custom button with haptics and animations
enum AppButtonVariant {
  primary,
  secondary,
  outline,
  ghost,
  danger,
  success,
  premium,
}

enum AppButtonSize {
  small,
  medium,
  large,
}

class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool isExpanded;
  final bool haptics;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.isExpanded = true,
    this.haptics = true,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (widget.onPressed != null && !widget.isLoading) {
      _controller.forward();
    }
  }

  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  void _onTap() {
    if (widget.onPressed != null && !widget.isLoading) {
      if (widget.haptics) {
        HapticFeedback.lightImpact();
      }
      widget.onPressed!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final buttonStyle = _getButtonStyle(isDark);
    final buttonHeight = _getButtonHeight();
    final textStyle = _getTextStyle();
    final iconSize = _getIconSize();

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        );
      },
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        onTap: _onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: buttonHeight,
          constraints: BoxConstraints(
            minWidth: widget.isExpanded ? double.infinity : 0,
          ),
          decoration: BoxDecoration(
            gradient: buttonStyle.gradient,
            color: buttonStyle.gradient == null ? buttonStyle.backgroundColor : null,
            borderRadius: AppSpacing.borderRadiusMd,
            border: buttonStyle.border,
            boxShadow: widget.onPressed != null && !widget.isLoading
                ? buttonStyle.shadow
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: widget.isExpanded ? AppSpacing.lg : AppSpacing.xl,
              ),
              child: Row(
                mainAxisSize: widget.isExpanded ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.isLoading) ...[
                    SizedBox(
                      width: iconSize,
                      height: iconSize,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(buttonStyle.textColor),
                      ),
                    ),
                  ] else ...[
                    if (widget.leadingIcon != null) ...[
                      Icon(
                        widget.leadingIcon,
                        size: iconSize,
                        color: buttonStyle.textColor,
                      ),
                      AppSpacing.hGapSm,
                    ],
                    Text(
                      widget.label,
                      style: textStyle.copyWith(color: buttonStyle.textColor),
                    ),
                    if (widget.trailingIcon != null) ...[
                      AppSpacing.hGapSm,
                      Icon(
                        widget.trailingIcon,
                        size: iconSize,
                        color: buttonStyle.textColor,
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  _ButtonStyle _getButtonStyle(bool isDark) {
    final isDisabled = widget.onPressed == null || widget.isLoading;

    switch (widget.variant) {
      case AppButtonVariant.primary:
        return _ButtonStyle(
          backgroundColor: isDisabled
              ? AppColors.primary.withOpacity(0.5)
              : AppColors.primary,
          textColor: Colors.white,
          shadow: AppShadows.primaryGlow,
        );

      case AppButtonVariant.secondary:
        return _ButtonStyle(
          backgroundColor: isDark
              ? AppColors.darkSurfaceElevated
              : AppColors.lightSurfaceElevated,
          textColor: isDark
              ? AppColors.darkTextPrimary
              : AppColors.lightTextPrimary,
        );

      case AppButtonVariant.outline:
        return _ButtonStyle(
          backgroundColor: Colors.transparent,
          textColor: isDark
              ? AppColors.darkTextPrimary
              : AppColors.lightTextPrimary,
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1.5,
          ),
        );

      case AppButtonVariant.ghost:
        return _ButtonStyle(
          backgroundColor: Colors.transparent,
          textColor: AppColors.primary,
        );

      case AppButtonVariant.danger:
        return _ButtonStyle(
          backgroundColor: isDisabled
              ? AppColors.error.withOpacity(0.5)
              : AppColors.error,
          textColor: Colors.white,
        );

      case AppButtonVariant.success:
        return _ButtonStyle(
          backgroundColor: isDisabled
              ? AppColors.success.withOpacity(0.5)
              : AppColors.success,
          textColor: Colors.white,
          shadow: AppShadows.successGlow,
        );

      case AppButtonVariant.premium:
        return _ButtonStyle(
          gradient: AppColors.premiumGradient,
          textColor: Colors.white,
        );
    }
  }

  double _getButtonHeight() {
    switch (widget.size) {
      case AppButtonSize.small:
        return AppSpacing.buttonHeightSmall;
      case AppButtonSize.medium:
        return AppSpacing.buttonHeightMedium;
      case AppButtonSize.large:
        return AppSpacing.buttonHeightLarge;
    }
  }

  TextStyle _getTextStyle() {
    switch (widget.size) {
      case AppButtonSize.small:
        return AppTypography.buttonSmall();
      case AppButtonSize.medium:
        return AppTypography.buttonMedium();
      case AppButtonSize.large:
        return AppTypography.buttonLarge();
    }
  }

  double _getIconSize() {
    switch (widget.size) {
      case AppButtonSize.small:
        return AppSpacing.iconSm;
      case AppButtonSize.medium:
        return AppSpacing.iconMd;
      case AppButtonSize.large:
        return AppSpacing.iconLg;
    }
  }
}

class _ButtonStyle {
  final Color? backgroundColor;
  final LinearGradient? gradient;
  final Color textColor;
  final BoxBorder? border;
  final List<BoxShadow>? shadow;

  _ButtonStyle({
    this.backgroundColor,
    this.gradient,
    required this.textColor,
    this.border,
    this.shadow,
  });
}

/// Icon-only button
class AppIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? color;
  final Color? backgroundColor;
  final double size;
  final bool haptics;

  const AppIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.color,
    this.backgroundColor,
    this.size = 44,
    this.haptics = true,
  });

  @override
  State<AppIconButton> createState() => _AppIconButtonState();
}

class _AppIconButtonState extends State<AppIconButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = widget.color ??
        (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary);
    final bgColor = widget.backgroundColor ??
        (isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceElevated);

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: () {
        if (widget.onPressed != null) {
          if (widget.haptics) {
            HapticFeedback.lightImpact();
          }
          widget.onPressed!();
        }
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: bgColor,
            shape: BoxShape.circle,
          ),
          child: Icon(
            widget.icon,
            size: widget.size * 0.5,
            color: iconColor,
          ),
        ),
      ),
    );
  }
}
