import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/theme.dart';

/// Custom habit grid cell with premium interactions
enum HabitCellState {
  empty,
  completed,
  partial,
  missed,
  future,
}

class HabitCell extends StatefulWidget {
  final HabitCellState state;
  final Color color;
  final double? value; // For count/minutes: 0.0 to 1.0 representing intensity
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool isToday;
  final double size;

  const HabitCell({
    super.key,
    required this.state,
    this.color = AppColors.primary,
    this.value,
    this.onTap,
    this.onLongPress,
    this.isToday = false,
    this.size = 32,
  });

  @override
  State<HabitCell> createState() => _HabitCellState();
}

class _HabitCellState extends State<HabitCell> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _controller.reverse();
  }

  void _onTapCancel() {
    setState(() => _isPressed = false);
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cellStyle = _getCellStyle(isDark);

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: () {
        if (widget.onTap != null) {
          HapticFeedback.lightImpact();
          widget.onTap!();
        }
      },
      onLongPress: () {
        if (widget.onLongPress != null) {
          HapticFeedback.mediumImpact();
          widget.onLongPress!();
        }
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.85 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: cellStyle.backgroundColor,
            borderRadius: BorderRadius.circular(widget.size * 0.2),
            border: widget.isToday
                ? Border.all(color: AppColors.primary, width: 2)
                : (cellStyle.borderColor != null
                    ? Border.all(color: cellStyle.borderColor!, width: 1)
                    : null),
            boxShadow: widget.state == HabitCellState.completed
                ? [
                    BoxShadow(
                      color: widget.color.withOpacity(0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: cellStyle.child,
        ),
      ),
    );
  }

  _CellStyle _getCellStyle(bool isDark) {
    switch (widget.state) {
      case HabitCellState.empty:
        return _CellStyle(
          backgroundColor: isDark
              ? AppColors.darkSurfaceElevated
              : AppColors.lightSurfaceElevated,
          borderColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        );

      case HabitCellState.completed:
        final intensity = widget.value ?? 1.0;
        return _CellStyle(
          backgroundColor: Color.lerp(
            widget.color.withOpacity(0.3),
            widget.color,
            intensity,
          )!,
          child: Icon(
            Icons.check_rounded,
            size: widget.size * 0.55,
            color: Colors.white,
          )
              .animate()
              .scale(
                begin: const Offset(0, 0),
                end: const Offset(1, 1),
                duration: 200.ms,
                curve: Curves.elasticOut,
              ),
        );

      case HabitCellState.partial:
        final intensity = widget.value ?? 0.5;
        return _CellStyle(
          backgroundColor: widget.color.withOpacity(0.2 + (intensity * 0.4)),
          child: Center(
            child: Container(
              width: widget.size * 0.4,
              height: widget.size * 0.4,
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(widget.size * 0.1),
              ),
            ),
          ),
        );

      case HabitCellState.missed:
        return _CellStyle(
          backgroundColor: isDark
              ? AppColors.darkSurfaceElevated
              : AppColors.lightSurfaceElevated,
          child: Icon(
            Icons.close_rounded,
            size: widget.size * 0.45,
            color: AppColors.error.withOpacity(0.6),
          ),
        );

      case HabitCellState.future:
        return _CellStyle(
          backgroundColor: isDark
              ? AppColors.darkSurface
              : AppColors.lightSurface,
          borderColor: (isDark ? AppColors.darkBorder : AppColors.lightBorder)
              .withOpacity(0.5),
        );
    }
  }
}

class _CellStyle {
  final Color backgroundColor;
  final Color? borderColor;
  final Widget? child;

  _CellStyle({
    required this.backgroundColor,
    this.borderColor,
    this.child,
  });
}

/// Habit heatmap cell (for count/minutes type)
class HeatmapCell extends StatelessWidget {
  final double intensity; // 0.0 to 1.0
  final Color color;
  final double size;
  final VoidCallback? onTap;
  final bool isToday;
  final String? tooltip;

  const HeatmapCell({
    super.key,
    required this.intensity,
    this.color = AppColors.primary,
    this.size = 32,
    this.onTap,
    this.isToday = false,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = intensity > 0
        ? AppColors.getHeatmapColor(intensity, isDark: isDark).withBlue(
            color.blue,
          )
        : (isDark ? AppColors.darkSurfaceElevated : AppColors.lightSurfaceElevated);

    Widget cell = GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: intensity > 0 ? color.withOpacity(0.2 + (intensity * 0.8)) : backgroundColor,
          borderRadius: BorderRadius.circular(size * 0.2),
          border: isToday
              ? Border.all(color: AppColors.primary, width: 2)
              : Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  width: 0.5,
                ),
        ),
      ),
    );

    if (tooltip != null) {
      cell = Tooltip(
        message: tooltip!,
        child: cell,
      );
    }

    return cell;
  }
}

/// Streak badge
class StreakBadge extends StatelessWidget {
  final int streak;
  final bool showFire;
  final bool compact;

  const StreakBadge({
    super.key,
    required this.streak,
    this.showFire = true,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final streakColor = AppColors.getStreakColor(streak);

    if (compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showFire)
            Text(
              '🔥',
              style: TextStyle(fontSize: 12),
            ),
          AppSpacing.hGapXs,
          Text(
            '$streak',
            style: AppTypography.labelMedium(color: streakColor),
          ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: streakColor.withOpacity(0.1),
        borderRadius: AppSpacing.borderRadiusFull,
        border: Border.all(
          color: streakColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showFire) ...[
            Text(
              '🔥',
              style: TextStyle(fontSize: 14),
            ),
            AppSpacing.hGapXs,
          ],
          Text(
            '$streak day${streak != 1 ? 's' : ''}',
            style: AppTypography.labelMedium(color: streakColor),
          ),
        ],
      ),
    );
  }
}

/// Momentum score indicator
class MomentumIndicator extends StatelessWidget {
  final int score; // 0-100
  final bool showLabel;

  const MomentumIndicator({
    super.key,
    required this.score,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = _getMomentumColor(score);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 80,
              height: 80,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: score / 100),
                duration: const Duration(milliseconds: 1000),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return CustomPaint(
                    painter: _MomentumPainter(
                      progress: value,
                      color: color,
                      trackColor: isDark
                          ? AppColors.darkSurfaceElevated
                          : AppColors.lightSurfaceElevated,
                    ),
                  );
                },
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$score',
                  style: AppTypography.h3(color: color),
                ),
              ],
            ),
          ],
        ),
        if (showLabel) ...[
          AppSpacing.vGapSm,
          Text(
            _getMomentumLabel(score),
            style: AppTypography.labelMedium(color: color),
          ),
        ],
      ],
    );
  }

  Color _getMomentumColor(int score) {
    if (score < 25) return AppColors.error;
    if (score < 50) return AppColors.warning;
    if (score < 75) return AppColors.info;
    return AppColors.success;
  }

  String _getMomentumLabel(int score) {
    if (score < 25) return 'Getting started';
    if (score < 50) return 'Building up';
    if (score < 75) return 'Good momentum';
    if (score < 90) return 'On fire!';
    return 'Unstoppable!';
  }
}

class _MomentumPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color trackColor;

  _MomentumPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;
    final strokeWidth = 8.0;

    // Track
    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      2.4, // Start angle
      4.9, // Sweep angle (not full circle)
      false,
      trackPaint,
    );

    // Progress
    final progressPaint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      2.4,
      4.9 * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MomentumPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
