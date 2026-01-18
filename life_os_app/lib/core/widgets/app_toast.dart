import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/theme.dart';

/// Custom toast types
enum ToastType {
  success,
  error,
  warning,
  info,
  neutral,
}

/// Custom premium toast - NO default SnackBar styling
class AppToast {
  static void show(
    BuildContext context, {
    required String message,
    ToastType type = ToastType.neutral,
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onAction,
    IconData? icon,
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (context) => _ToastWidget(
        message: message,
        type: type,
        icon: icon,
        actionLabel: actionLabel,
        onAction: onAction,
        onDismiss: () => entry.remove(),
        duration: duration,
      ),
    );

    overlay.insert(entry);
  }

  static void success(BuildContext context, String message) {
    show(context, message: message, type: ToastType.success);
  }

  static void error(BuildContext context, String message) {
    show(context, message: message, type: ToastType.error);
  }

  static void warning(BuildContext context, String message) {
    show(context, message: message, type: ToastType.warning);
  }

  static void info(BuildContext context, String message) {
    show(context, message: message, type: ToastType.info);
  }
}

class _ToastWidget extends StatefulWidget {
  final String message;
  final ToastType type;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onDismiss;
  final Duration duration;

  const _ToastWidget({
    required this.message,
    required this.type,
    this.icon,
    this.actionLabel,
    this.onAction,
    required this.onDismiss,
    required this.duration,
  });

  @override
  State<_ToastWidget> createState() => _ToastWidgetState();
}

class _ToastWidgetState extends State<_ToastWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isVisible = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _controller.forward();

    Future.delayed(widget.duration, () {
      if (mounted && _isVisible) {
        _dismiss();
      }
    });
  }

  void _dismiss() async {
    setState(() => _isVisible = false);
    await _controller.reverse();
    widget.onDismiss();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final toastStyle = _getToastStyle(isDark);

    return Positioned(
      bottom: MediaQuery.of(context).padding.bottom + AppSpacing.xxl,
      left: AppSpacing.lg,
      right: AppSpacing.lg,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Opacity(
            opacity: _controller.value,
            child: Transform.translate(
              offset: Offset(0, 20 * (1 - _controller.value)),
              child: child,
            ),
          );
        },
        child: Material(
          color: Colors.transparent,
          child: GestureDetector(
            onHorizontalDragEnd: (_) => _dismiss(),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: toastStyle.backgroundColor,
                borderRadius: AppSpacing.borderRadiusMd,
                border: Border.all(
                  color: toastStyle.borderColor,
                  width: 1,
                ),
                boxShadow: AppShadows.getShadow(ShadowSize.large, isDark: isDark),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: toastStyle.iconBackgroundColor,
                      borderRadius: AppSpacing.borderRadiusSm,
                    ),
                    child: Icon(
                      widget.icon ?? toastStyle.icon,
                      size: AppSpacing.iconMd,
                      color: toastStyle.iconColor,
                    ),
                  ),
                  AppSpacing.hGapMd,
                  Expanded(
                    child: Text(
                      widget.message,
                      style: AppTypography.bodyMedium(
                        color: toastStyle.textColor,
                      ),
                    ),
                  ),
                  if (widget.actionLabel != null) ...[
                    AppSpacing.hGapMd,
                    GestureDetector(
                      onTap: () {
                        widget.onAction?.call();
                        _dismiss();
                      },
                      child: Text(
                        widget.actionLabel!,
                        style: AppTypography.buttonSmall(
                          color: toastStyle.actionColor,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  _ToastStyle _getToastStyle(bool isDark) {
    switch (widget.type) {
      case ToastType.success:
        return _ToastStyle(
          backgroundColor: isDark
              ? AppColors.success.withOpacity(0.15)
              : AppColors.success.withOpacity(0.1),
          borderColor: AppColors.success.withOpacity(0.3),
          iconBackgroundColor: AppColors.success.withOpacity(0.2),
          iconColor: AppColors.success,
          textColor: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          actionColor: AppColors.success,
          icon: Icons.check_circle_rounded,
        );

      case ToastType.error:
        return _ToastStyle(
          backgroundColor: isDark
              ? AppColors.error.withOpacity(0.15)
              : AppColors.error.withOpacity(0.1),
          borderColor: AppColors.error.withOpacity(0.3),
          iconBackgroundColor: AppColors.error.withOpacity(0.2),
          iconColor: AppColors.error,
          textColor: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          actionColor: AppColors.error,
          icon: Icons.error_rounded,
        );

      case ToastType.warning:
        return _ToastStyle(
          backgroundColor: isDark
              ? AppColors.warning.withOpacity(0.15)
              : AppColors.warning.withOpacity(0.1),
          borderColor: AppColors.warning.withOpacity(0.3),
          iconBackgroundColor: AppColors.warning.withOpacity(0.2),
          iconColor: AppColors.warning,
          textColor: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          actionColor: AppColors.warning,
          icon: Icons.warning_rounded,
        );

      case ToastType.info:
        return _ToastStyle(
          backgroundColor: isDark
              ? AppColors.info.withOpacity(0.15)
              : AppColors.info.withOpacity(0.1),
          borderColor: AppColors.info.withOpacity(0.3),
          iconBackgroundColor: AppColors.info.withOpacity(0.2),
          iconColor: AppColors.info,
          textColor: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          actionColor: AppColors.info,
          icon: Icons.info_rounded,
        );

      case ToastType.neutral:
        return _ToastStyle(
          backgroundColor: isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurface,
          borderColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          iconBackgroundColor: isDark ? AppColors.darkSurfaceHighest : AppColors.lightSurfaceElevated,
          iconColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          textColor: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          actionColor: AppColors.primary,
          icon: Icons.notifications_rounded,
        );
    }
  }
}

class _ToastStyle {
  final Color backgroundColor;
  final Color borderColor;
  final Color iconBackgroundColor;
  final Color iconColor;
  final Color textColor;
  final Color actionColor;
  final IconData icon;

  _ToastStyle({
    required this.backgroundColor,
    required this.borderColor,
    required this.iconBackgroundColor,
    required this.iconColor,
    required this.textColor,
    required this.actionColor,
    required this.icon,
  });
}

/// Celebration overlay (confetti replacement - tasteful)
class CelebrationOverlay extends StatefulWidget {
  final Widget child;
  final bool show;
  final VoidCallback? onComplete;

  const CelebrationOverlay({
    super.key,
    required this.child,
    this.show = false,
    this.onComplete,
  });

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay> {
  @override
  void didUpdateWidget(CelebrationOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.show && !oldWidget.show) {
      Future.delayed(const Duration(milliseconds: 1500), () {
        widget.onComplete?.call();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (widget.show)
          Positioned.fill(
            child: IgnorePointer(
              child: Stack(
                children: List.generate(12, (index) {
                  return Positioned(
                    left: (index % 4) * 100.0,
                    top: (index ~/ 4) * 200.0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.chartColors[index % AppColors.chartColors.length],
                        shape: BoxShape.circle,
                      ),
                    )
                        .animate(onPlay: (c) => c.forward())
                        .fadeIn(duration: 200.ms)
                        .then()
                        .moveY(begin: 0, end: 400, duration: 1000.ms, curve: Curves.easeIn)
                        .fadeOut(delay: 800.ms, duration: 200.ms),
                  );
                }),
              ),
            ),
          ),
      ],
    );
  }
}
